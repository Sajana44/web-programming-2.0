# JWT Authentication — Week 3 Live Class Task

Full documentation of the JWT-based authentication added to the Spring MVC
Employee Registration project.

---

## 1. The Task

> Create an API for basic authentication with username and password. Upon
> matching credentials, generate a JWT token and return it to the client. The
> client then sends a `POST` request with form data along with the JWT. The
> server must validate the JWT first, then insert the data into the database.
> If the token is incorrect → reply "incorrect JWT token". If the token is
> expired → reply "expired token".

So there are three responsibilities:

1. **Login API** — verify username/password, issue a signed JWT.
2. **Token validation** — check the JWT on protected requests.
3. **Protected write API** — only insert into the DB when the JWT is valid.

---

## 2. What is a JWT?

A **JSON Web Token** is a compact, URL-safe string with three
Base64URL-encoded parts joined by dots:

```
HEADER.PAYLOAD.SIGNATURE
```

- **Header** — algorithm + token type, e.g. `{"alg":"HS256","typ":"JWT"}`.
- **Payload (Claims)** — JSON object with information about the user.
  Standard claims used here:
  - `sub` — subject (the username)
  - `iat` — issued-at timestamp
  - `exp` — expiration timestamp
- **Signature** — `HMAC-SHA256(base64(header) + "." + base64(payload), secret)`.
  The signature lets the server detect any tampering: if even one byte of the
  header or payload changes, the signature no longer matches.

JWTs are **stateless**: the server does not store sessions. All the info
needed to authenticate the user lives inside the token itself, and the
signature proves it was issued by the server.

---

## 3. High-Level Flow

```
   ┌────────┐  1. POST /api/auth/login {user,pass}        ┌──────────┐
   │        │ ──────────────────────────────────────────▶ │          │
   │ Client │                                              │  Server  │
   │        │ ◀────────── 2. { token: "<jwt>" } ────────── │          │
   │        │                                              │          │
   │        │  3. POST /api/employees                      │          │
   │        │     Authorization: Bearer <jwt>              │          │
   │        │     { name, email, ... }                     │          │
   │        │ ──────────────────────────────────────────▶ │          │
   │        │                                              │ validate │
   │        │                                              │   JWT    │
   │        │                                              │   then   │
   │        │                                              │  INSERT  │
   │        │ ◀──────── 4. 200 { employee: {...} } ─────── │          │
   └────────┘                                              └──────────┘
```

If step 3 has no token / a tampered token → `401 Incorrect JWT token`.
If step 3's token has expired → `401 Expired JWT token`.

---

## 4. Code Walkthrough

### 4.1 Dependencies — `pom.xml`

Added the **JJWT 0.12.6** library (split into API + runtime impl + Jackson
binding):

```xml
<dependency>
    <groupId>io.jsonwebtoken</groupId>
    <artifactId>jjwt-api</artifactId>
    <version>0.12.6</version>
</dependency>
<dependency>
    <groupId>io.jsonwebtoken</groupId>
    <artifactId>jjwt-impl</artifactId>
    <version>0.12.6</version>
    <scope>runtime</scope>
</dependency>
<dependency>
    <groupId>io.jsonwebtoken</groupId>
    <artifactId>jjwt-jackson</artifactId>
    <version>0.12.6</version>
    <scope>runtime</scope>
</dependency>
```

Why three artifacts? JJWT separates the public API from its runtime
implementation, allowing the JSON parser (Jackson here) to be swapped.

### 4.2 `JwtUtil` — generates and validates tokens

File: [src/main/java/com/example/security/JwtUtil.java](src/main/java/com/example/security/JwtUtil.java)

Responsibilities:

- **Hold the secret key** used to sign/verify HS256 tokens. Must be ≥ 256 bits
  (32 bytes) — JJWT enforces this.
- **`generateToken(username)`** — builds a JWT with `sub`, `iat`, `exp` and
  signs it.
- **`validateToken(token)`** — parses the token, throws
  - `ExpiredJwtException` if `exp` is in the past
  - `JwtException` (or one of its subclasses) for any other problem —
    bad signature, malformed string, unsupported algorithm, etc.

Key snippet:

```java
public String generateToken(String username) {
    Date now = new Date();
    Date expiry = new Date(now.getTime() + EXPIRATION_MS); // 5 minutes
    return Jwts.builder()
            .subject(username)
            .issuedAt(now)
            .expiration(expiry)
            .signWith(key)
            .compact();
}

public Claims validateToken(String token) {
    return Jwts.parser()
            .verifyWith(key)
            .build()
            .parseSignedClaims(token)
            .getPayload();
}
```

The token expires after **5 minutes** (`EXPIRATION_MS = 5 * 60 * 1000`) so
the "expired token" path is easy to test.

### 4.3 `AuthController` — the login API

File: [src/main/java/com/example/controller/AuthController.java](src/main/java/com/example/controller/AuthController.java)

```
POST /api/auth/login
Content-Type: application/json
{ "username": "admin", "password": "password123" }
```

Logic:

1. Read the JSON body into a `Map<String,String>`.
2. Compare against the demo credentials (`admin` / `password123`).
   In a real app these would come from a `users` table with hashed
   (BCrypt/Argon2) passwords.
3. On match → call `jwtUtil.generateToken(username)` and return:
   ```json
   { "status": "success", "token": "eyJhbGciOiJIUzI1NiJ9..." }
   ```
4. On mismatch → return `401`:
   ```json
   { "status": "error", "message": "Invalid credentials" }
   ```

### 4.4 `JwtAuthInterceptor` — validates the token on every protected request

File: [src/main/java/com/example/security/JwtAuthInterceptor.java](src/main/java/com/example/security/JwtAuthInterceptor.java)

Implements Spring's `HandlerInterceptor`. Its `preHandle` method runs
**before** the controller method and can short-circuit the request by
returning `false`.

Algorithm:

1. Read the `Authorization` header.
2. If missing or doesn't start with `Bearer ` → `401 Incorrect JWT token`.
3. Strip the `Bearer ` prefix and call `JwtUtil.validateToken`.
4. Catch:
   - `ExpiredJwtException` → `401 Expired JWT token`
   - `JwtException` → `401 Incorrect JWT token`
5. Otherwise return `true` and Spring lets the request flow into the
   controller.

The error response is hand-written JSON via Jackson's `ObjectMapper`, since
at this point we are below the `@ResponseBody` machinery:

```java
private void writeError(HttpServletResponse response, String message) throws Exception {
    response.setStatus(HttpServletResponse.SC_UNAUTHORIZED);
    response.setContentType("application/json");
    Map<String, Object> body = new HashMap<>();
    body.put("status", "error");
    body.put("message", message);
    response.getWriter().write(MAPPER.writeValueAsString(body));
}
```

### 4.5 Wiring the interceptor — `dispatcher-servlet.xml`

File: [src/main/webapp/WEB-INF/dispatcher-servlet.xml](src/main/webapp/WEB-INF/dispatcher-servlet.xml)

```xml
<mvc:interceptors>
    <mvc:interceptor>
        <mvc:mapping path="/api/employees"/>
        <mvc:mapping path="/api/employees/**"/>
        <mvc:mapping path="/api/register"/>
        <mvc:exclude-mapping path="/api/auth/**"/>
        <bean class="com.example.security.JwtAuthInterceptor"/>
    </mvc:interceptor>
</mvc:interceptors>
```

- All `/api/employees…` and `/api/register` calls go through the JWT check.
- `/api/auth/**` is excluded — otherwise nobody could ever log in.
- The JSP form endpoints (`/register`, `/register/summary`) are **not**
  intercepted, so the existing browser flow keeps working.

### 4.6 Untouched: `EmployeeController`

The controller never had to be modified. The interceptor sits in front of
it. When the JWT is valid, the request reaches `createEmployee(...)`
exactly as before, validation runs (`@Valid`), and the row is inserted via
`EmployeeService` → `EmployeeDAO` → `JdbcTemplate`.

---

## 5. Request / Response Examples

### 5.1 Login (success)

```http
POST /SpringMvcHelloWorld/api/auth/login
Content-Type: application/json

{ "username": "admin", "password": "password123" }
```

```json
HTTP/1.1 200 OK
{
  "status": "success",
  "token": "eyJhbGciOiJIUzI1NiJ9.eyJzdWIiOiJhZG1pbiIsImlhdCI6MTcuLi4sImV4cCI6MTcuLi59.signature"
}
```

### 5.2 Login (wrong password)

```json
HTTP/1.1 401 Unauthorized
{ "status": "error", "message": "Invalid credentials" }
```

### 5.3 Create employee (valid token)

```http
POST /SpringMvcHelloWorld/api/employees
Authorization: Bearer eyJhbGciOiJIUzI1NiJ9...
Content-Type: application/json

{
  "name": "Abiral",
  "email": "abiral@example.com",
  "contactNumber": "9800000000",
  "position": "Engineer"
}
```

```json
HTTP/1.1 200 OK
{
  "status": "success",
  "message": "Employee registered successfully",
  "employee": { "id": 7, "name": "Abiral", ... }
}
```

### 5.4 Create employee (no / tampered token)

```json
HTTP/1.1 401 Unauthorized
{ "status": "error", "message": "Incorrect JWT token" }
```

### 5.5 Create employee (expired token — wait > 5 min)

```json
HTTP/1.1 401 Unauthorized
{ "status": "error", "message": "Expired JWT token" }
```

---

## 6. How to Run and Test

1. **Build:** `./run.sh` (or `mvn clean package` then deploy the WAR to
   the bundled `apache-tomcat-10.1.52`).
2. **Login** with curl:
   ```bash
   curl -s -X POST http://localhost:8080/SpringMvcHelloWorld/api/auth/login \
        -H "Content-Type: application/json" \
        -d '{"username":"admin","password":"password123"}'
   ```
3. **Save the token** into a shell variable:
   ```bash
   TOKEN=$(curl -s -X POST .../api/auth/login \
       -H "Content-Type: application/json" \
       -d '{"username":"admin","password":"password123"}' \
       | jq -r .token)
   ```
4. **Insert an employee:**
   ```bash
   curl -X POST http://localhost:8080/SpringMvcHelloWorld/api/employees \
        -H "Authorization: Bearer $TOKEN" \
        -H "Content-Type: application/json" \
        -d '{"name":"Abiral","email":"a@b.com","contactNumber":"9800000000","position":"Engineer"}'
   ```
5. **Test failure paths:**
   - Drop the header → "Incorrect JWT token".
   - Change one character of the token → "Incorrect JWT token".
   - Wait 6 minutes, reuse the token → "Expired JWT token".

---

## 7. Discoveries & Discussion Points (for the Live Class)

- **Stateless auth.** Because the signature is part of the token, the server
  does not need a session table. Every request is independently verifiable.
- **Secret length.** JJWT's `Keys.hmacShaKeyFor` rejects secrets shorter than
  256 bits for HS256. This prevents a common foot-gun where developers use
  `"secret"` as a key.
- **Order of exception handling matters.** `ExpiredJwtException` extends
  `JwtException`, so it must be caught **first**, otherwise the "expired"
  branch is never reached and every expired token reports as "incorrect".
- **Interceptor vs. Filter vs. Spring Security.**
  - A **Filter** runs before Spring MVC even sees the request.
  - A **HandlerInterceptor** runs inside Spring MVC and has access to
    handler metadata.
  - **Spring Security** is the production-grade option but adds significant
    configuration. For a teaching project an interceptor is the lightest
    thing that demonstrates the concept end-to-end.
- **Excluding the login route.** Forgetting `<mvc:exclude-mapping
  path="/api/auth/**"/>` would create a chicken-and-egg problem: you'd need
  a token to log in.
- **Where the JWT lives in HTTP.** Convention is the `Authorization` header
  with the `Bearer ` scheme — never in URL query params (they leak into
  logs, browser history, referer headers).
- **Refresh tokens.** A 5-minute access token is good for testing the
  expiry path, but in real apps you also issue a longer-lived refresh
  token that is exchanged for a new access token.
- **Storage on the client.** For SPAs, storing JWTs in `localStorage` is
  vulnerable to XSS; `httpOnly` cookies are safer but require CSRF
  protection. Discuss the trade-offs.
- **Password storage.** The demo hardcodes credentials. The next step is a
  `users` table where passwords are hashed with BCrypt and verified via
  `BCryptPasswordEncoder.matches(...)`.

---

## 8. File Map

| Layer | File |
| --- | --- |
| Dependency | [pom.xml](pom.xml) |
| Token util | [src/main/java/com/example/security/JwtUtil.java](src/main/java/com/example/security/JwtUtil.java) |
| Login API | [src/main/java/com/example/controller/AuthController.java](src/main/java/com/example/controller/AuthController.java) |
| Token guard | [src/main/java/com/example/security/JwtAuthInterceptor.java](src/main/java/com/example/security/JwtAuthInterceptor.java) |
| MVC config | [src/main/webapp/WEB-INF/dispatcher-servlet.xml](src/main/webapp/WEB-INF/dispatcher-servlet.xml) |
| Protected endpoint (unchanged) | [src/main/java/com/example/controller/EmployeeController.java](src/main/java/com/example/controller/EmployeeController.java) |
