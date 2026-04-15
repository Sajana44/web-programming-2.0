<!-- # Employee Registration - Spring MVC REST API with Validation

## Complete Teaching Guide

---

## Table of Contents

1. [Prerequisites & Concepts Students Must Know](#1-prerequisites--concepts-students-must-know)
2. [What We Are Building](#2-what-we-are-building)
3. [Architecture Overview](#3-architecture-overview)
4. [Project Structure](#4-project-structure)
5. [Step 1: Setting Up Dependencies (pom.xml)](#step-1-setting-up-dependencies-pomxml)
6. [Step 2: Creating the Model/POJO with Validation (Employee.java)](#step-2-creating-the-modelpojo-with-validation-employeejava)
7. [Step 3: Creating the Service Layer (EmployeeService.java)](#step-3-creating-the-service-layer-employeeservicejava)
8. [Step 4: Creating the Controller with REST API Endpoints (EmployeeController.java)](#step-4-creating-the-controller-with-rest-api-endpoints-employeecontrollerjava)
9. [Step 5: Configuring Spring MVC (dispatcher-servlet.xml & web.xml)](#step-5-configuring-spring-mvc-dispatcher-servletxml--webxml)
10. [Step 6: Creating the Views (JSP Pages)](#step-6-creating-the-views-jsp-pages)
11. [How Data Binding Works (Detailed Explanation)](#how-data-binding-works-detailed-explanation)
12. [How Validation Works (Detailed Explanation)](#how-validation-works-detailed-explanation)
13. [Complete Request Flow — From Browser to Response](#complete-request-flow--from-browser-to-response)
14. [Testing the API](#testing-the-api)
    - [Testing with Web Browser](#testing-with-web-browser)
    - [Testing with CURL](#testing-with-curl)
    - [Testing with Postman](#testing-with-postman)
15. [Common Mistakes & Troubleshooting](#common-mistakes--troubleshooting)
16. [Student Exercises](#student-exercises)
17. [Key Terminology Glossary](#key-terminology-glossary)

---

## 1. Prerequisites & Concepts Students Must Know

Before starting this project, students should understand the following concepts:

### Java Basics
- **Classes and Objects** — Creating classes with fields, constructors, getters/setters
- **Annotations** — What `@` symbols mean in Java (metadata attached to classes/methods/fields)
- **Packages and Imports** — How Java organizes code into packages

### Web Basics
- **HTTP Methods** — `GET` (retrieve data), `POST` (create data), `PUT` (update data), `DELETE` (remove data)
- **HTTP Status Codes** — `200 OK`, `400 Bad Request`, `404 Not Found`
- **JSON Format** — JavaScript Object Notation for data exchange:
  ```json
  {
      "name": "John",
      "email": "john@example.com"
  }
  ```
- **Client-Server Model** — Browser (client) sends requests, server processes and responds

### Spring MVC Basics
- **What is MVC?**
  - **Model** — The data (Java objects/POJOs)
  - **View** — The presentation (JSP pages that render HTML)
  - **Controller** — The logic (Java classes that handle requests and decide what to do)

- **What is a Servlet?**
  - A Java class that handles HTTP requests and generates responses
  - Spring's `DispatcherServlet` is a special servlet that acts as the **front controller** — it receives ALL requests and routes them to the correct controller method

### What is a REST API?
- **REST** (Representational State Transfer) is an architectural style for building web services
- A **REST API** exposes endpoints (URLs) that clients can call to perform operations on resources
- Each endpoint uses a specific **HTTP method** to indicate the operation:

| Operation | HTTP Method | Example URL | Description |
|-----------|-------------|-------------|-------------|
| Create | POST | `/api/employees` | Add a new employee |
| Read All | GET | `/api/employees` | Get list of all employees |
| Read One | GET | `/api/employees/1` | Get employee with ID 1 |
| Update | PUT | `/api/employees/1` | Update employee with ID 1 |
| Delete | DELETE | `/api/employees/1` | Delete employee with ID 1 |

This pattern is called **CRUD** — Create, Read, Update, Delete.

---

## 2. What We Are Building

We are building an **Employee Registration System** that demonstrates:

| Feature | Description |
|---------|-------------|
| **REST API endpoints** | Accept and return JSON data for all CRUD operations |
| **Form-based registration** | A JSP page that sends data as JSON to the API |
| **Data Binding** | Automatically maps JSON request data into Java objects |
| **Server-side Validation** | Validates data using annotations (`@NotBlank`, `@Email`, `@Pattern`) |
| **Error Handling** | Returns structured validation error messages when data is invalid |
| **In-memory Storage** | Stores employee data in a `ConcurrentHashMap` (no database needed) |

### Core Components We Will Create

| Component | File | Purpose |
|-----------|------|---------|
| POJO (Model) | `Employee.java` | Data class with validation rules |
| Service Layer | `EmployeeService.java` | Business logic + in-memory CRUD operations |
| Controller | `EmployeeController.java` | HTTP request handling + REST API endpoints |
| Form View | `employeeForm.jsp` | Registration form that sends JSON via JavaScript |
| Summary View | `employeeSummary.jsp` | Displays registered employee details |
| Spring Config | `dispatcher-servlet.xml` | Configures Spring MVC components |
| Web Config | `web.xml` | Registers DispatcherServlet |

---

## 3. Architecture Overview

### How the Layers Connect

```
┌─────────────────────────────────────────────────────────────────────┐
│                        CLIENT (Browser / Postman / CURL)            │
│                                                                     │
│  Sends HTTP requests with JSON data                                 │
│  Receives HTTP responses with JSON data                             │
└──────────────────────────────┬──────────────────────────────────────┘
                               │
                               ▼
┌─────────────────────────────────────────────────────────────────────┐
│                   TOMCAT SERVER (Web Container)                      │
│                                                                     │
│  ┌───────────────────────────────────────────────────────────────┐  │
│  │              DispatcherServlet (Front Controller)              │  │
│  │                                                               │  │
│  │  1. Receives ALL HTTP requests                                │  │
│  │  2. Routes to correct Controller method based on URL          │  │
│  │  3. Triggers Jackson for JSON ↔ Java conversion               │  │
│  │  4. Triggers Hibernate Validator for @Valid checks            │  │
│  │  5. Forwards to ViewResolver for JSP rendering                │  │
│  └───────────────────────────┬───────────────────────────────────┘  │
│                              │                                      │
│                              ▼                                      │
│  ┌───────────────────────────────────────────────────────────────┐  │
│  │               CONTROLLER LAYER (EmployeeController)           │  │
│  │                                                               │  │
│  │  - Receives pre-processed request data (JSON already          │  │
│  │    converted to Employee object, validation already done)     │  │
│  │  - Checks BindingResult for validation errors                 │  │
│  │  - Calls Service layer for business operations                │  │
│  │  - Returns ResponseEntity with JSON (API) or View name (JSP) │  │
│  └───────────────────────────┬───────────────────────────────────┘  │
│                              │                                      │
│                              ▼                                      │
│  ┌───────────────────────────────────────────────────────────────┐  │
│  │                SERVICE LAYER (EmployeeService)                 │  │
│  │                                                               │  │
│  │  - Contains business logic                                    │  │
│  │  - Manages data storage (ConcurrentHashMap)                   │  │
│  │  - Generates unique IDs (AtomicLong)                          │  │
│  │  - CRUD operations: register, getAll, getById, update, delete │  │
│  └───────────────────────────┬───────────────────────────────────┘  │
│                              │                                      │
│                              ▼                                      │
│  ┌───────────────────────────────────────────────────────────────┐  │
│  │                  MODEL LAYER (Employee POJO)                   │  │
│  │                                                               │  │
│  │  - Plain Java object with fields: id, name, email,           │  │
│  │    contactNumber, position                                    │  │
│  │  - Validation annotations define the rules                    │  │
│  │  - Getters/Setters for Jackson serialization                  │  │
│  └───────────────────────────────────────────────────────────────┘  │
└─────────────────────────────────────────────────────────────────────┘
```

### Why Do We Separate Into Layers?

| Layer | Responsibility | Analogy |
|-------|---------------|---------|
| **Controller** | Handles HTTP requests/responses | The **receptionist** — receives visitors and directs them |
| **Service** | Business logic and data operations | The **manager** — does the actual work |
| **Model** | Data structure and validation rules | The **form template** — defines what information is needed |

**Principle:** Each layer has ONE job. The controller does NOT store data. The service does NOT handle HTTP. This is called **Separation of Concerns**.

---

## 4. Project Structure

```
src/main/
├── java/com/example/
│   ├── controller/
│   │   ├── HelloController.java           ← Basic greeting controller (MVC demo)
│   │   └── EmployeeController.java        ← REST API + Form endpoints
│   ├── model/
│   │   └── Employee.java                  ← POJO with validation annotations
│   └── service/
│       └── EmployeeService.java           ← CRUD operations with in-memory storage
└── webapp/
    ├── css/
    │   └── style.css                      ← External stylesheet
    └── WEB-INF/
        ├── dispatcher-servlet.xml         ← Spring MVC configuration
        ├── web.xml                        ← Web application configuration
        └── views/
            ├── hello.jsp                  ← Simple greeting page
            ├── employeeForm.jsp           ← Registration form (sends JSON)
            └── employeeSummary.jsp        ← Summary display page
```

---

## Step 1: Setting Up Dependencies (pom.xml)

**File:** `pom.xml`

Before writing any Java code, we need to add the required libraries. Three key dependencies are needed beyond the basic Spring MVC setup:

### 1.1 Jackson Databind — For JSON Processing

```xml
<dependency>
    <groupId>com.fasterxml.jackson.core</groupId>
    <artifactId>jackson-databind</artifactId>
    <version>2.17.0</version>
</dependency>
```

**What it does:** Jackson is a JSON library that Spring MVC uses to automatically:
- **Deserialize** (convert) incoming JSON request bodies into Java objects (when using `@RequestBody`)
- **Serialize** (convert) Java objects into JSON response bodies (when using `@ResponseBody`)

**Why we need it:** Without Jackson, Spring cannot understand JSON. When `<mvc:annotation-driven/>` is configured and Jackson is on the classpath, Spring automatically registers `MappingJackson2HttpMessageConverter`, which handles all JSON ↔ Java conversion.

**Teach this way:** "Jackson is like a translator between JSON (the language browsers speak) and Java objects (the language our server speaks)."

### 1.2 Hibernate Validator — For Bean Validation

```xml
<dependency>
    <groupId>org.hibernate.validator</groupId>
    <artifactId>hibernate-validator</artifactId>
    <version>8.0.1.Final</version>
</dependency>
```

**What it does:** Hibernate Validator is the reference implementation of the **Jakarta Bean Validation** specification. It provides the runtime engine that processes validation annotations like `@NotBlank`, `@Email`, `@Pattern`, etc.

**Why we need it:** The validation annotations (`@NotBlank`, etc.) are just interfaces — they define the rules but don't actually check anything. Hibernate Validator is the engine that reads these annotations and performs the actual validation checks at runtime.

**Teach this way:** "The `@NotBlank` annotation is like a rule written on paper. Hibernate Validator is the person who actually reads the rule and checks if the data follows it."

### 1.3 Expressly — For Expression Language

```xml
<dependency>
    <groupId>org.glassfish.expressly</groupId>
    <artifactId>expressly</artifactId>
    <version>5.0.0</version>
</dependency>
```

**What it does:** Hibernate Validator requires a Jakarta Expression Language (EL) implementation at runtime to evaluate dynamic expressions in validation messages.

**Why we need it:** Without this, Hibernate Validator throws a runtime error. This is a transitive dependency of Hibernate Validator.

### Complete Dependencies Summary

| Dependency | Version | Purpose | Required For |
|-----------|---------|---------|--------------|
| spring-webmvc | 6.2.10 | Core MVC framework | Controllers, views, routing |
| jakarta.servlet-api | 6.0.0 | Servlet API (provided by Tomcat) | HTTP handling |
| jackson-databind | 2.17.0 | JSON ↔ Java conversion | `@RequestBody`, `@ResponseBody` |
| hibernate-validator | 8.0.1.Final | Validation engine | `@Valid`, `@NotBlank`, `@Email`, `@Pattern` |
| expressly | 5.0.0 | Expression Language for validators | Required by Hibernate Validator |
| jakarta.servlet.jsp.jstl | 3.0.0/3.0.1 | JSP Standard Tag Library | JSP views |

---

## Step 2: Creating the Model/POJO with Validation (Employee.java)

**File:** `src/main/java/com/example/model/Employee.java`

The Model is the **first thing we create** because it defines what data our application works with.

### 2.1 The Complete Code

```java
package com.example.model;

import jakarta.validation.constraints.Email;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Pattern;

public class Employee {

    private Long id;

    @NotBlank(message = "Name is required")
    private String name;

    @NotBlank(message = "Email is required")
    @Email(message = "Email must be a valid email address")
    private String email;

    @NotBlank(message = "Contact number is required")
    @Pattern(regexp = "^\\d{10}$", message = "Contact number must be exactly 10 digits")
    private String contactNumber;

    @NotBlank(message = "Position is required")
    private String position;

    // No-argument constructor (REQUIRED by Jackson for JSON deserialization)
    public Employee() {
    }

    // Parameterized constructor (used by the service layer)
    public Employee(String name, String email, String contactNumber, String position) {
        this.name = name;
        this.email = email;
        this.contactNumber = contactNumber;
        this.position = position;
    }

    // Getters and Setters for all fields (id, name, email, contactNumber, position)
    // ...
}
```

### 2.2 Fields Explained

| Field | Type | Description |
|-------|------|-------------|
| `id` | Long | Auto-generated unique identifier (set by the service layer, NOT by the client) |
| `name` | String | The employee's full name |
| `email` | String | The employee's email address |
| `contactNumber` | String | The employee's 10-digit phone number (String, not int — because phone numbers can start with 0) |
| `position` | String | The employee's job position/title |

### 2.3 Validation Annotations Explained In Detail

Each validation annotation is imported from `jakarta.validation.constraints` and is processed at runtime by Hibernate Validator when `@Valid` is used in the controller.

#### `@NotBlank` — Ensures the field is not null, not empty, and not just whitespace

```java
@NotBlank(message = "Name is required")
private String name;
```

- **What it checks:** The value must NOT be `null`, must NOT be an empty string `""`, and must NOT be only whitespace `"   "`
- **Why use `@NotBlank` instead of `@NotNull`?**

| Annotation | `null` | `""` (empty) | `"   "` (whitespace) | `"John"` |
|-----------|--------|--------------|---------------------|----------|
| `@NotNull` | FAIL | PASS | PASS | PASS |
| `@NotEmpty` | FAIL | FAIL | PASS | PASS |
| `@NotBlank` | FAIL | FAIL | FAIL | PASS |

**`@NotBlank` is the strictest** — it catches all three invalid cases. Use this for required text fields.

- **Applied to:** `name`, `email`, `contactNumber`, `position` (all fields are required)
- **`message` attribute:** Defines the custom error text returned to the client when validation fails

#### `@Email` — Validates email format

```java
@NotBlank(message = "Email is required")
@Email(message = "Email must be a valid email address")
private String email;
```

- **What it checks:** The value must follow the standard email format — it must contain `@` and a valid domain structure
- **Why TWO annotations?** `@Email` alone considers an empty string `""` as VALID. By combining `@NotBlank` + `@Email`, we ensure the email is both **present** AND **correctly formatted**.

| Input | `@NotBlank` | `@Email` | Combined Result |
|-------|-------------|----------|-----------------|
| `null` | FAIL | PASS (null skipped) | FAIL |
| `""` | FAIL | PASS (empty allowed) | FAIL |
| `"john"` | PASS | FAIL (no @) | FAIL |
| `"john@"` | PASS | FAIL (no domain) | FAIL |
| `"john@example.com"` | PASS | PASS | PASS |

#### `@Pattern` — Validates against a regular expression

```java
@NotBlank(message = "Contact number is required")
@Pattern(regexp = "^\\d{10}$", message = "Contact number must be exactly 10 digits")
private String contactNumber;
```

- **What it checks:** The value must match the regular expression `^\d{10}$`
- **Regex breakdown (teach this character by character):**

| Symbol | Meaning | Example |
|--------|---------|---------|
| `^` | Start of string — nothing can come before | Ensures no prefix |
| `\d` | Any single digit (0-9) | Matches `5`, `0`, `9` |
| `{10}` | Exactly 10 of the previous thing | Must be exactly 10 digits |
| `$` | End of string — nothing can come after | Ensures no suffix |

- **Why `\\d` in Java?** In Java strings, `\` is an escape character. To represent the regex `\d`, you need `\\d` in the Java string.

| Input | Valid? | Reason |
|-------|--------|--------|
| `"1234567890"` | YES | Exactly 10 digits |
| `"9876543210"` | YES | Exactly 10 digits |
| `"123"` | NO | Only 3 digits (too short) |
| `"12345678901"` | NO | 11 digits (too long) |
| `"123-456-7890"` | NO | Contains dashes (not digits) |
| `"abcdefghij"` | NO | Contains letters (not digits) |
| `"12345 67890"` | NO | Contains a space |

### 2.4 Validation Summary Table

| Field | Annotations | Rule | Error Message |
|-------|-------------|------|---------------|
| `name` | `@NotBlank` | Must not be blank | "Name is required" |
| `email` | `@NotBlank` + `@Email` | Must not be blank + valid email format | "Email is required" / "Email must be a valid email address" |
| `contactNumber` | `@NotBlank` + `@Pattern` | Must not be blank + exactly 10 digits | "Contact number is required" / "Contact number must be exactly 10 digits" |
| `position` | `@NotBlank` | Must not be blank | "Position is required" |

### 2.5 Why the POJO Needs Specific Methods

| Method | Required By | Purpose |
|--------|-------------|---------|
| **No-arg constructor** `Employee()` | Jackson | When Jackson receives JSON, it first creates an empty object using this constructor, then fills in the fields using setters |
| **Getter methods** (`getName()`, etc.) | Jackson + JSP | Jackson uses getters to convert the object to JSON. JSP uses them via Expression Language (`${employee.name}` calls `getName()`) |
| **Setter methods** (`setName()`, etc.) | Jackson | Jackson uses setters to populate the object from JSON fields |
| **Parameterized constructor** | Service layer | Convenience constructor for creating Employee objects in code |

**Key insight for students:** If you remove the no-arg constructor, Jackson will throw an error. If you remove the setters, Jackson cannot populate the object from JSON. If you remove the getters, Jackson cannot convert the object to JSON.

---

## Step 3: Creating the Service Layer (EmployeeService.java)

**File:** `src/main/java/com/example/service/EmployeeService.java`

The Service layer contains **business logic** and handles data operations. It sits between the Controller (which handles HTTP) and the data store.

### 3.1 The Complete Code

```java
package com.example.service;

import com.example.model.Employee;
import org.springframework.stereotype.Service;

import java.util.ArrayList;
import java.util.List;
import java.util.Map;
import java.util.concurrent.ConcurrentHashMap;
import java.util.concurrent.atomic.AtomicLong;

@Service
public class EmployeeService {

    private final Map<Long, Employee> employeeStore = new ConcurrentHashMap<>();
    private final AtomicLong idCounter = new AtomicLong(1);

    // CREATE - Register a new employee
    public Employee registerEmployee(String name, String email, String contactNumber, String position) {
        Employee employee = new Employee(name, email, contactNumber, position);
        Long id = idCounter.getAndIncrement();
        employee.setId(id);
        employeeStore.put(id, employee);
        return employee;
    }

    // READ - Get all employees
    public List<Employee> getAllEmployees() {
        return new ArrayList<>(employeeStore.values());
    }

    // READ - Get a single employee by ID
    public Employee getEmployeeById(Long id) {
        return employeeStore.get(id);
    }

    // UPDATE - Update an existing employee
    public Employee updateEmployee(Long id, Employee updated) {
        Employee existing = employeeStore.get(id);
        if (existing == null) {
            return null;
        }
        existing.setName(updated.getName());
        existing.setEmail(updated.getEmail());
        existing.setContactNumber(updated.getContactNumber());
        existing.setPosition(updated.getPosition());
        return existing;
    }

    // DELETE - Remove an employee
    public boolean deleteEmployee(Long id) {
        return employeeStore.remove(id) != null;
    }
}
```

### 3.2 Key Concepts Explained

#### `@Service` Annotation

```java
@Service
public class EmployeeService {
```

- **What it does:** Marks this class as a Spring **service component**
- **How it works:** When Spring starts, `<context:component-scan base-package="com.example"/>` in `dispatcher-servlet.xml` scans the `com.example` package. It finds `@Service` on this class and automatically creates an instance (a **bean**) and registers it in the **Spring Application Context**
- **Why it matters:** Other classes (like EmployeeController) can then use `@Autowired` to get this instance injected automatically — no need to manually create it with `new EmployeeService()`

#### `ConcurrentHashMap` — Thread-Safe In-Memory Storage

```java
private final Map<Long, Employee> employeeStore = new ConcurrentHashMap<>();
```

- **What it is:** A `Map` that stores key-value pairs: `ID → Employee`
- **Why `ConcurrentHashMap` instead of `HashMap`?**
  - A web server handles **multiple requests simultaneously** (different users at the same time)
  - `HashMap` is NOT thread-safe — simultaneous reads/writes can corrupt data
  - `ConcurrentHashMap` IS thread-safe — it uses internal locking to ensure data consistency

**Teach this way:** "Imagine a whiteboard where multiple people are writing at the same time. `HashMap` has no protection — people might overwrite each other. `ConcurrentHashMap` has an invisible coordinator ensuring everyone takes turns."

#### `AtomicLong` — Thread-Safe ID Generator

```java
private final AtomicLong idCounter = new AtomicLong(1);
```

- **What it is:** A counter that starts at `1` and increments by `1` for each new employee
- **Why `AtomicLong` instead of `long`?**
  - If two requests arrive simultaneously, a regular `long` counter could give both the SAME ID
  - `AtomicLong.getAndIncrement()` is an **atomic operation** — it reads the current value AND increments it in a single, uninterruptible step

**Example:**
```
Request A calls getAndIncrement() → gets 1 (counter becomes 2)
Request B calls getAndIncrement() → gets 2 (counter becomes 3)
// Both get unique IDs, even if they execute at the exact same millisecond
```

### 3.3 CRUD Methods Explained

| Method | HTTP Operation | Description | Returns |
|--------|---------------|-------------|---------|
| `registerEmployee(...)` | CREATE (POST) | Creates a new employee with auto-generated ID, stores in map | The created Employee with ID |
| `getAllEmployees()` | READ (GET) | Retrieves all employees from the map | List of all Employees |
| `getEmployeeById(id)` | READ (GET) | Retrieves one employee by ID | Employee or `null` if not found |
| `updateEmployee(id, employee)` | UPDATE (PUT) | Updates an existing employee's fields | Updated Employee or `null` if not found |
| `deleteEmployee(id)` | DELETE (DELETE) | Removes an employee from the map | `true` if deleted, `false` if not found |

#### Walkthrough: `registerEmployee()` Method

```java
public Employee registerEmployee(String name, String email, String contactNumber, String position) {
    // Step 1: Create a new Employee object with the provided data
    Employee employee = new Employee(name, email, contactNumber, position);

    // Step 2: Generate a unique ID (1, 2, 3, ...)
    Long id = idCounter.getAndIncrement();

    // Step 3: Set the ID on the employee
    employee.setId(id);

    // Step 4: Store the employee in the map (key = ID, value = Employee)
    employeeStore.put(id, employee);

    // Step 5: Return the employee (now with ID) back to the controller
    return employee;
}
```

**Important note for students:** Data is stored **in memory only**. All data is lost when the server restarts. In a production application, this would be replaced with a database (e.g., using Spring Data JPA with MySQL or PostgreSQL).

---

## Step 4: Creating the Controller with REST API Endpoints (EmployeeController.java)

**File:** `src/main/java/com/example/controller/EmployeeController.java`

The Controller is the most important file to understand. It connects everything together — receiving HTTP requests, triggering validation, calling the service, and returning responses.

### 4.1 The Complete Code

```java
package com.example.controller;

import com.example.model.Employee;
import com.example.service.EmployeeService;
import jakarta.validation.Valid;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.ResponseEntity;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.validation.BindingResult;
import org.springframework.validation.FieldError;
import org.springframework.web.bind.annotation.DeleteMapping;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.ResponseBody;

import java.util.HashMap;
import java.util.List;
import java.util.Map;

@Controller
public class EmployeeController {

    @Autowired
    private EmployeeService employeeService;

    // ==================== JSP VIEW ENDPOINTS ====================

    @GetMapping("/register")
    public String showRegistrationForm() {
        return "employeeForm";
    }

    @PostMapping("/register")
    public String registerEmployee(
            @RequestParam("name") String name,
            @RequestParam("email") String email,
            @RequestParam("contactNumber") String contactNumber,
            @RequestParam("position") String position,
            Model model) {
        Employee employee = employeeService.registerEmployee(name, email, contactNumber, position);
        model.addAttribute("employee", employee);
        return "employeeSummary";
    }

    @GetMapping("/register/summary")
    public String showSummary(
            @RequestParam("name") String name,
            @RequestParam("email") String email,
            @RequestParam("contactNumber") String contactNumber,
            @RequestParam("position") String position,
            Model model) {
        Employee employee = new Employee(name, email, contactNumber, position);
        model.addAttribute("employee", employee);
        return "employeeSummary";
    }

    // ==================== REST API ENDPOINTS ====================

    // CREATE - POST /api/employees
    @PostMapping("/api/employees")
    @ResponseBody
    public ResponseEntity<?> createEmployee(
            @Valid @RequestBody Employee employee,
            BindingResult bindingResult) {

        if (bindingResult.hasErrors()) {
            return buildErrorResponse(bindingResult);
        }

        Employee registered = employeeService.registerEmployee(
                employee.getName(), employee.getEmail(),
                employee.getContactNumber(), employee.getPosition());

        Map<String, Object> response = new HashMap<>();
        response.put("status", "success");
        response.put("message", "Employee registered successfully");
        response.put("employee", registered);
        return ResponseEntity.ok(response);
    }

    // Backward-compatible endpoint (used by the JSP form)
    @PostMapping("/api/register")
    @ResponseBody
    public ResponseEntity<?> registerEmployeeApi(
            @Valid @RequestBody Employee employee,
            BindingResult bindingResult) {
        return createEmployee(employee, bindingResult);
    }

    // READ ALL - GET /api/employees
    @GetMapping("/api/employees")
    @ResponseBody
    public ResponseEntity<?> getAllEmployees() {
        List<Employee> employees = employeeService.getAllEmployees();

        Map<String, Object> response = new HashMap<>();
        response.put("status", "success");
        response.put("count", employees.size());
        response.put("employees", employees);
        return ResponseEntity.ok(response);
    }

    // READ ONE - GET /api/employees/{id}
    @GetMapping("/api/employees/{id}")
    @ResponseBody
    public ResponseEntity<?> getEmployeeById(@PathVariable("id") Long id) {
        Employee employee = employeeService.getEmployeeById(id);

        if (employee == null) {
            Map<String, Object> response = new HashMap<>();
            response.put("status", "error");
            response.put("message", "Employee not found with id: " + id);
            return ResponseEntity.status(404).body(response);
        }

        Map<String, Object> response = new HashMap<>();
        response.put("status", "success");
        response.put("employee", employee);
        return ResponseEntity.ok(response);
    }

    // UPDATE - PUT /api/employees/{id}
    @PutMapping("/api/employees/{id}")
    @ResponseBody
    public ResponseEntity<?> updateEmployee(
            @PathVariable("id") Long id,
            @Valid @RequestBody Employee employee,
            BindingResult bindingResult) {

        if (bindingResult.hasErrors()) {
            return buildErrorResponse(bindingResult);
        }

        Employee updated = employeeService.updateEmployee(id, employee);

        if (updated == null) {
            Map<String, Object> response = new HashMap<>();
            response.put("status", "error");
            response.put("message", "Employee not found with id: " + id);
            return ResponseEntity.status(404).body(response);
        }

        Map<String, Object> response = new HashMap<>();
        response.put("status", "success");
        response.put("message", "Employee updated successfully");
        response.put("employee", updated);
        return ResponseEntity.ok(response);
    }

    // DELETE - DELETE /api/employees/{id}
    @DeleteMapping("/api/employees/{id}")
    @ResponseBody
    public ResponseEntity<?> deleteEmployee(@PathVariable("id") Long id) {
        boolean deleted = employeeService.deleteEmployee(id);

        if (!deleted) {
            Map<String, Object> response = new HashMap<>();
            response.put("status", "error");
            response.put("message", "Employee not found with id: " + id);
            return ResponseEntity.status(404).body(response);
        }

        Map<String, Object> response = new HashMap<>();
        response.put("status", "success");
        response.put("message", "Employee deleted successfully");
        return ResponseEntity.ok(response);
    }

    // Helper method to build validation error response
    private ResponseEntity<?> buildErrorResponse(BindingResult bindingResult) {
        Map<String, String> errors = new HashMap<>();
        for (FieldError error : bindingResult.getFieldErrors()) {
            errors.put(error.getField(), error.getDefaultMessage());
        }

        Map<String, Object> response = new HashMap<>();
        response.put("status", "error");
        response.put("errors", errors);
        return ResponseEntity.badRequest().body(response);
    }
}
```

### 4.2 Understanding the Two Types of Endpoints

This controller has TWO types of endpoints. This is important for students to understand:

#### Type 1: JSP View Endpoints (Returns HTML Pages)

```java
@GetMapping("/register")
public String showRegistrationForm() {
    return "employeeForm";  // ← This is a VIEW NAME, not JSON
}
```

- Returns a **String** (view name)
- Spring's **ViewResolver** converts `"employeeForm"` → `/WEB-INF/views/employeeForm.jsp`
- The JSP is rendered into HTML and sent to the browser
- No `@ResponseBody` annotation

#### Type 2: REST API Endpoints (Returns JSON Data)

```java
@PostMapping("/api/employees")
@ResponseBody                      // ← THIS makes it return JSON instead of a view
public ResponseEntity<?> createEmployee(...) {
    return ResponseEntity.ok(response);  // ← Returns data, not a view name
}
```

- Has `@ResponseBody` annotation — tells Spring to write the return value directly as JSON
- Returns `ResponseEntity<?>` — allows control over HTTP status code and response body
- Jackson converts the Java Map/Object to JSON automatically

**Key distinction for students:**
| Without `@ResponseBody` | With `@ResponseBody` |
|-------------------------|---------------------|
| Return value is a **view name** | Return value is **data** (converted to JSON) |
| Spring looks for a JSP file | Spring sends JSON to the client |
| Used for browser pages | Used for API calls |

### 4.3 Every Annotation Explained

#### `@Controller`
```java
@Controller
public class EmployeeController {
```
Marks this class as a Spring MVC controller. Spring creates an instance of this class and registers it to handle HTTP requests.

#### `@Autowired`
```java
@Autowired
private EmployeeService employeeService;
```
**Dependency Injection** — Spring automatically finds the `EmployeeService` bean (created by `@Service`) and injects it here. You do NOT need to write `new EmployeeService()`.

**Teach this way:** "Instead of the controller going to find the service, Spring delivers the service to the controller — like a waiter bringing food to your table instead of you going to the kitchen."

#### `@GetMapping`, `@PostMapping`, `@PutMapping`, `@DeleteMapping`
```java
@GetMapping("/api/employees")      // Handles GET requests to /api/employees
@PostMapping("/api/employees")     // Handles POST requests to /api/employees
@PutMapping("/api/employees/{id}") // Handles PUT requests to /api/employees/1, /api/employees/2, etc.
@DeleteMapping("/api/employees/{id}") // Handles DELETE requests
```
Maps a specific HTTP method + URL path to a controller method.

#### `@ResponseBody`
```java
@ResponseBody
public ResponseEntity<?> createEmployee(...) {
```
Tells Spring: "Do NOT look for a JSP view. Instead, convert the return value directly to JSON and write it to the HTTP response body." Jackson handles the conversion.

#### `@RequestBody`
```java
public ResponseEntity<?> createEmployee(@Valid @RequestBody Employee employee, ...) {
```
Tells Spring: "Read the HTTP request body, and convert the JSON into an `Employee` Java object." Jackson handles the conversion.

**Example:** When this JSON arrives:
```json
{"name": "John Doe", "email": "john@example.com", "contactNumber": "1234567890", "position": "Developer"}
```
Spring + Jackson automatically creates an `Employee` object with all fields populated. This is **data binding**.

#### `@Valid`
```java
public ResponseEntity<?> createEmployee(@Valid @RequestBody Employee employee, BindingResult bindingResult) {
```
Triggers Jakarta Bean Validation on the `Employee` object. All validation annotations (`@NotBlank`, `@Email`, `@Pattern`) on the Employee class are checked. If any fail, the errors are captured in the `BindingResult` parameter.

**Important:** `@Valid` must come BEFORE `@RequestBody` in the parameter list. The `BindingResult` must come IMMEDIATELY AFTER the validated parameter.

#### `@PathVariable`
```java
@GetMapping("/api/employees/{id}")
public ResponseEntity<?> getEmployeeById(@PathVariable("id") Long id) {
```
Extracts a value from the URL path. For example, in `/api/employees/5`, the `{id}` part is extracted as `5` and converted to a `Long`.

#### `ResponseEntity<?>`
A wrapper that lets you control the full HTTP response:
```java
return ResponseEntity.ok(response);                // 200 OK
return ResponseEntity.badRequest().body(response);  // 400 Bad Request
return ResponseEntity.status(404).body(response);   // 404 Not Found
```

The `?` is a **wildcard generic** — it means the body can be any type (Map, String, Employee, etc.).

### 4.4 REST API Endpoints Summary

| HTTP Method | URL | Purpose | Request Body | Success Response | Error Response |
|-------------|-----|---------|-------------|-----------------|----------------|
| `POST` | `/api/employees` | Create a new employee | JSON Employee | 200 + employee with ID | 400 + validation errors |
| `GET` | `/api/employees` | Get all employees | None | 200 + list of employees | — |
| `GET` | `/api/employees/{id}` | Get one employee by ID | None | 200 + employee | 404 + "not found" |
| `PUT` | `/api/employees/{id}` | Update an employee | JSON Employee | 200 + updated employee | 400 (validation) / 404 (not found) |
| `DELETE` | `/api/employees/{id}` | Delete an employee | None | 200 + success message | 404 + "not found" |

### 4.5 Understanding the Error Response Helper Method

```java
private ResponseEntity<?> buildErrorResponse(BindingResult bindingResult) {
    // Step 1: Create a map to hold field → error message pairs
    Map<String, String> errors = new HashMap<>();

    // Step 2: Loop through all validation errors
    for (FieldError error : bindingResult.getFieldErrors()) {
        // error.getField() → "email", "name", etc.
        // error.getDefaultMessage() → "Email must be a valid email address", etc.
        errors.put(error.getField(), error.getDefaultMessage());
    }

    // Step 3: Build the response
    Map<String, Object> response = new HashMap<>();
    response.put("status", "error");
    response.put("errors", errors);

    // Step 4: Return 400 Bad Request with the error details
    return ResponseEntity.badRequest().body(response);
}
```

This produces a response like:
```json
{
    "status": "error",
    "errors": {
        "name": "Name is required",
        "email": "Email must be a valid email address",
        "contactNumber": "Contact number must be exactly 10 digits"
    }
}
```

**Why is this a separate method?** Because both `createEmployee()` and `updateEmployee()` need to handle validation errors. Instead of duplicating the code, we extract it into a reusable helper method. This follows the **DRY principle** (Don't Repeat Yourself).

---

## Step 5: Configuring Spring MVC (dispatcher-servlet.xml & web.xml)

### 5.1 web.xml — Web Application Configuration

**File:** `src/main/webapp/WEB-INF/web.xml`

```xml
<?xml version="1.0" encoding="UTF-8"?>
<web-app xmlns="https://jakarta.ee/xml/ns/jakartaee"
         xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance"
         xsi:schemaLocation="https://jakarta.ee/xml/ns/jakartaee
         https://jakarta.ee/xml/ns/jakartaee/web-app_6_0.xsd"
         version="6.0">

    <servlet>
        <servlet-name>dispatcher</servlet-name>
        <servlet-class>org.springframework.web.servlet.DispatcherServlet</servlet-class>
        <init-param>
            <param-name>contextConfigLocation</param-name>
            <param-value>/WEB-INF/dispatcher-servlet.xml</param-value>
        </init-param>
        <load-on-startup>1</load-on-startup>
    </servlet>

    <servlet-mapping>
        <servlet-name>dispatcher</servlet-name>
        <url-pattern>/</url-pattern>
    </servlet-mapping>
</web-app>
```

**Line-by-line explanation:**

| Configuration | What it Does |
|---------------|-------------|
| `<servlet-class>DispatcherServlet</servlet-class>` | Registers Spring's DispatcherServlet as the **front controller** |
| `contextConfigLocation` → `dispatcher-servlet.xml` | Tells DispatcherServlet where to find the Spring configuration |
| `<load-on-startup>1</load-on-startup>` | Initialize when the server starts (not on first request). The `1` means high priority |
| `<url-pattern>/</url-pattern>` | Route ALL requests through the DispatcherServlet |

**Teach this way:** "web.xml is like the building directory — it tells the server: 'All visitors should go to the DispatcherServlet reception desk first.'"

### 5.2 dispatcher-servlet.xml — Spring MVC Configuration

**File:** `src/main/webapp/WEB-INF/dispatcher-servlet.xml`

```xml
<?xml version="1.0" encoding="UTF-8"?>
<beans xmlns="http://www.springframework.org/schema/beans"
       xmlns:mvc="http://www.springframework.org/schema/mvc"
       xmlns:context="http://www.springframework.org/schema/context"
       xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance"
       xsi:schemaLocation="
            http://www.springframework.org/schema/beans
            http://www.springframework.org/schema/beans/spring-beans.xsd
            http://www.springframework.org/schema/context
            http://www.springframework.org/schema/context/spring-context.xsd
            http://www.springframework.org/schema/mvc
            http://www.springframework.org/schema/mvc/spring-mvc.xsd">

    <context:component-scan base-package="com.example"/>
    <mvc:annotation-driven/>
    <mvc:resources mapping="/css/**" location="/css/"/>

    <bean class="org.springframework.web.servlet.view.InternalResourceViewResolver">
        <property name="prefix" value="/WEB-INF/views/"/>
        <property name="suffix" value=".jsp"/>
    </bean>
</beans>
```

**Each line explained:**

| Configuration | What it Does | Why We Need It |
|---------------|-------------|----------------|
| `<context:component-scan base-package="com.example"/>` | Scans `com.example` package and all sub-packages for `@Controller`, `@Service`, `@Component`, `@Repository` annotations | Automatically discovers and registers our EmployeeController and EmployeeService |
| `<mvc:annotation-driven/>` | Enables annotation-based MVC: `@GetMapping`, `@PostMapping`, `@RequestBody`, `@ResponseBody`, `@Valid`, etc. Also auto-registers Jackson for JSON when it's on the classpath | Without this, none of the annotations in our controller would work |
| `<mvc:resources mapping="/css/**" location="/css/"/>` | Maps URL `/css/anything` to the physical `/css/` directory | Serves CSS files directly without routing through controllers |
| `InternalResourceViewResolver` | Converts view name to JSP file path | `"employeeForm"` → `/WEB-INF/views/employeeForm.jsp` |

**How the ViewResolver works:**

```
Controller returns: "employeeForm"
                          ↓
ViewResolver adds prefix: "/WEB-INF/views/" + "employeeForm"
                          ↓
ViewResolver adds suffix: "/WEB-INF/views/employeeForm" + ".jsp"
                          ↓
Final path: "/WEB-INF/views/employeeForm.jsp"
```

---

## Step 6: Creating the Views (JSP Pages)

### 6.1 employeeForm.jsp — Registration Form That Sends JSON to API

**File:** `src/main/webapp/WEB-INF/views/employeeForm.jsp`

This is a registration form that uses **JavaScript `fetch()`** to send form data as **JSON** to the REST API, instead of using traditional HTML form submission.

```html
<%@ page contentType="text/html;charset=UTF-8" language="java" %>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>Employee Registration</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css">
    <style>
        .error-message { color: #d32f2f; font-size: 0.85em; display: none; margin-top: 4px; }
        .input-error { border-color: #d32f2f !important; }
        .error-banner { background-color: #ffebee; color: #d32f2f; padding: 12px;
                        border-radius: 6px; margin-bottom: 16px; display: none; }
        .success-banner { background-color: #e8f5e9; color: #2e7d32; padding: 12px;
                          border-radius: 6px; margin-bottom: 16px; display: none; }
    </style>
</head>
<body>
    <div class="card">
        <h1>Employee Registration</h1>

        <div id="successBanner" class="success-banner"></div>
        <div id="errorBanner" class="error-banner"></div>

        <form id="registrationForm">
            <label for="name">Name</label>
            <input type="text" id="name" name="name" required>
            <div class="error-message" id="name-error"></div>

            <label for="email">Email</label>
            <input type="email" id="email" name="email" required>
            <div class="error-message" id="email-error"></div>

            <label for="contactNumber">Contact Number</label>
            <input type="tel" id="contactNumber" name="contactNumber" required>
            <div class="error-message" id="contactNumber-error"></div>

            <label for="position">Position</label>
            <input type="text" id="position" name="position" required>
            <div class="error-message" id="position-error"></div>

            <button type="submit">Submit</button>
        </form>
    </div>

    <script>
        document.getElementById('registrationForm').addEventListener('submit', function(e) {
            e.preventDefault();

            // Clear previous errors
            document.querySelectorAll('.error-message').forEach(el => {
                el.style.display = 'none';
                el.textContent = '';
            });
            document.querySelectorAll('.input-error').forEach(el => el.classList.remove('input-error'));
            document.getElementById('errorBanner').style.display = 'none';
            document.getElementById('successBanner').style.display = 'none';

            // Build JSON object from form fields
            const data = {
                name: document.getElementById('name').value,
                email: document.getElementById('email').value,
                contactNumber: document.getElementById('contactNumber').value,
                position: document.getElementById('position').value
            };

            // Send JSON to the REST API using fetch()
            fetch('${pageContext.request.contextPath}/api/register', {
                method: 'POST',
                headers: { 'Content-Type': 'application/json' },
                body: JSON.stringify(data)
            })
            .then(response => response.json())
            .then(result => {
                if (result.status === 'success') {
                    // Show success and redirect to summary page
                    const successBanner = document.getElementById('successBanner');
                    successBanner.textContent = 'Employee registered successfully! Redirecting...';
                    successBanner.style.display = 'block';

                    setTimeout(() => {
                        window.location.href = '${pageContext.request.contextPath}/register/summary'
                            + '?name=' + encodeURIComponent(result.employee.name)
                            + '&email=' + encodeURIComponent(result.employee.email)
                            + '&contactNumber=' + encodeURIComponent(result.employee.contactNumber)
                            + '&position=' + encodeURIComponent(result.employee.position);
                    }, 1000);
                } else if (result.status === 'error') {
                    // Display validation errors from the server
                    const errorBanner = document.getElementById('errorBanner');
                    errorBanner.textContent = 'Please fix the errors below.';
                    errorBanner.style.display = 'block';

                    for (const [field, message] of Object.entries(result.errors)) {
                        const errorDiv = document.getElementById(field + '-error');
                        const inputEl = document.getElementById(field);
                        if (errorDiv) {
                            errorDiv.textContent = message;
                            errorDiv.style.display = 'block';
                        }
                        if (inputEl) {
                            inputEl.classList.add('input-error');
                        }
                    }
                }
            })
            .catch(err => {
                const errorBanner = document.getElementById('errorBanner');
                errorBanner.textContent = 'An unexpected error occurred. Please try again.';
                errorBanner.style.display = 'block';
            });
        });
    </script>
</body>
</html>
```

### How the Form Sends JSON to the API (Step-by-Step)

#### Step A: Prevent Default Form Submission

```javascript
e.preventDefault();
```

- Normal HTML forms send data as `application/x-www-form-urlencoded` (like `name=John&email=john@example.com`)
- We want to send **JSON** instead, so we prevent the default behavior

#### Step B: Build a JavaScript Object from Form Fields

```javascript
const data = {
    name: document.getElementById('name').value,
    email: document.getElementById('email').value,
    contactNumber: document.getElementById('contactNumber').value,
    position: document.getElementById('position').value
};
```

- Reads the value of each input field
- Creates a JavaScript object that mirrors the `Employee` POJO structure

#### Step C: Send JSON via fetch()

```javascript
fetch('${pageContext.request.contextPath}/api/register', {
    method: 'POST',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify(data)    // Convert JS object to JSON string
})
```

- `fetch()` sends an HTTP request asynchronously (without page reload)
- `method: 'POST'` — we're creating data
- `headers: { 'Content-Type': 'application/json' }` — tells the server the body is JSON
- `JSON.stringify(data)` — converts the JavaScript object to a JSON string

**What gets sent to the server:**
```
POST /api/register HTTP/1.1
Content-Type: application/json

{"name":"John Doe","email":"john@example.com","contactNumber":"1234567890","position":"Developer"}
```

#### Step D: Handle the JSON Response

```javascript
.then(response => response.json())
.then(result => {
    if (result.status === 'success') {
        // Redirect to summary page
    } else if (result.status === 'error') {
        // Show validation errors under each field
    }
})
```

- `.then(response => response.json())` — parse the server's JSON response into a JavaScript object
- Check `result.status` to determine what happened
- Display errors or redirect on success

#### Step E: Display Validation Errors Under Each Field

```javascript
for (const [field, message] of Object.entries(result.errors)) {
    document.getElementById(field + '-error').textContent = message;
    document.getElementById(field + '-error').style.display = 'block';
    document.getElementById(field).classList.add('input-error');
}
```

- The server returns errors like `{ "email": "Email must be a valid email address" }`
- For each error, we find the corresponding `<div id="email-error">` and set its text
- We also add the `input-error` CSS class to highlight the input with a red border

**How the error IDs connect:**

| Server Error Key | Error Div ID | Input ID |
|-----------------|--------------|----------|
| `"name"` | `"name-error"` | `"name"` |
| `"email"` | `"email-error"` | `"email"` |
| `"contactNumber"` | `"contactNumber-error"` | `"contactNumber"` |
| `"position"` | `"position-error"` | `"position"` |

**Convention:** The error div ID = field name + "-error". This is why the naming must be consistent between the POJO field names and the HTML element IDs.

### 6.2 employeeSummary.jsp — Registration Summary Page

**File:** `src/main/webapp/WEB-INF/views/employeeSummary.jsp`

```html
<%@ page contentType="text/html;charset=UTF-8" language="java" %>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Registration Summary</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css">
</head>
<body>
    <div class="card">
        <h1>Registration Summary</h1>
        <table>
            <tr><th>Name</th><td>${employee.name}</td></tr>
            <tr><th>Email</th><td>${employee.email}</td></tr>
            <tr><th>Contact Number</th><td>${employee.contactNumber}</td></tr>
            <tr><th>Position</th><td>${employee.position}</td></tr>
        </table>
        <a class="back-link" href="${pageContext.request.contextPath}/register">
            Register Another Employee
        </a>
    </div>
</body>
</html>
```

**Key Concepts:**

- **Expression Language (EL):** `${employee.name}` calls `employee.getName()` on the `Employee` object stored in the Model
- **How the data gets here:** The controller does `model.addAttribute("employee", employee)`, which makes the object available to the JSP as `${employee}`
- **`${pageContext.request.contextPath}`:** Returns the application's base URL path (e.g., `/SpringMvcHelloWorld`), ensuring links work correctly regardless of deployment path

---

## How Data Binding Works (Detailed Explanation)

**Data binding** is the process where Spring automatically converts incoming JSON data into a Java object (POJO).

### The Complete Flow

```
Client sends JSON       Spring receives        Jackson deserializes       Employee POJO created
─────────────────→     the request         →   JSON → Java object     →  and ready to use
                                                                          in controller
```

### Step-by-Step Walkthrough

**1. Client sends a POST request** with `Content-Type: application/json` and a JSON body:

```json
{
    "name": "John Doe",
    "email": "john@example.com",
    "contactNumber": "1234567890",
    "position": "Developer"
}
```

**2. Spring's DispatcherServlet** receives the request and matches it to the controller method annotated with `@PostMapping("/api/employees")`.

**3. Spring sees `@RequestBody`** on the `Employee` parameter and knows it needs to convert the request body into an `Employee` object.

**4. Jackson's `MappingJackson2HttpMessageConverter`** is invoked because the `Content-Type` is `application/json`:

```
Step 4a: Jackson calls new Employee()          ← Uses the no-arg constructor
Step 4b: Jackson reads "name": "John Doe"      ← Calls employee.setName("John Doe")
Step 4c: Jackson reads "email": "john@..."     ← Calls employee.setEmail("john@example.com")
Step 4d: Jackson reads "contactNumber": "123..." ← Calls employee.setContactNumber("1234567890")
Step 4e: Jackson reads "position": "Developer"  ← Calls employee.setPosition("Developer")
```

**Important:** The JSON field names must match the Java field names (or the getter/setter method names following JavaBean convention).

**5. The fully populated `Employee` object** is passed to the controller method as a parameter.

### Why Data Binding Matters

**Without data binding (manual approach — tedious and error-prone):**
```java
ObjectMapper mapper = new ObjectMapper();
JsonNode json = mapper.readTree(request.getBody());
Employee emp = new Employee();
emp.setName(json.get("name").asText());
emp.setEmail(json.get("email").asText());
emp.setContactNumber(json.get("contactNumber").asText());
emp.setPosition(json.get("position").asText());
```

**With data binding (Spring approach — clean and automatic):**
```java
public ResponseEntity<?> createEmployee(@RequestBody Employee employee) {
    // employee is already fully populated — ready to use!
}
```

---

## How Validation Works (Detailed Explanation)

Validation ensures that incoming data meets the required rules **before** it is processed by the business logic.

### The Complete Flow

```
JSON deserialized       @Valid triggers          Hibernate Validator
into Employee POJO  →   validation engine    →   checks each annotation
                                                        │
                                              ┌─────────┴─────────┐
                                              │                   │
                                        All valid?          Any invalid?
                                              │                   │
                                    Continue to            Errors captured
                                    service layer          in BindingResult
                                              │                   │
                                    Return success        Return 400 + errors
```

### Step-by-Step Walkthrough

**1. After data binding**, Spring sees `@Valid` on the `Employee` parameter:
```java
public ResponseEntity<?> createEmployee(@Valid @RequestBody Employee employee, BindingResult bindingResult)
```

**2. Spring delegates to Hibernate Validator**, which inspects every field in the Employee class for validation annotations.

**3. For each annotated field**, the validator checks the constraint:

| Field | Check | Input | Result |
|-------|-------|-------|--------|
| `name` | `@NotBlank` → is `""` not blank? | `""` | FAIL — "Name is required" |
| `email` | `@NotBlank` → is `"not-an-email"` not blank? | `"not-an-email"` | PASS |
| `email` | `@Email` → is `"not-an-email"` a valid email? | `"not-an-email"` | FAIL — "Email must be a valid email address" |
| `contactNumber` | `@NotBlank` → is `"123"` not blank? | `"123"` | PASS |
| `contactNumber` | `@Pattern` → does `"123"` match `^\d{10}$`? | `"123"` | FAIL — "Contact number must be exactly 10 digits" |
| `position` | `@NotBlank` → is `""` not blank? | `""` | FAIL — "Position is required" |

**4. If any constraint fails**, the error is recorded in the `BindingResult` object with:
- The **field name** (e.g., `"email"`)
- The **error message** (e.g., `"Email must be a valid email address"`)

**5. The controller checks `bindingResult.hasErrors()`**:
```java
if (bindingResult.hasErrors()) {
    Map<String, String> errors = new HashMap<>();
    for (FieldError error : bindingResult.getFieldErrors()) {
        errors.put(error.getField(), error.getDefaultMessage());
    }
    return ResponseEntity.badRequest().body(errorResponse);
}
```

### Example: Invalid Data Request and Response

**Request (invalid data):**
```json
{
    "name": "",
    "email": "not-an-email",
    "contactNumber": "123",
    "position": ""
}
```

**Response (400 Bad Request):**
```json
{
    "status": "error",
    "errors": {
        "name": "Name is required",
        "email": "Email must be a valid email address",
        "contactNumber": "Contact number must be exactly 10 digits",
        "position": "Position is required"
    }
}
```

### Example: Valid Data Request and Response

**Request (valid data):**
```json
{
    "name": "John Doe",
    "email": "john@example.com",
    "contactNumber": "1234567890",
    "position": "Developer"
}
```

**Response (200 OK):**
```json
{
    "status": "success",
    "message": "Employee registered successfully",
    "employee": {
        "id": 1,
        "name": "John Doe",
        "email": "john@example.com",
        "contactNumber": "1234567890",
        "position": "Developer"
    }
}
```

---

## Complete Request Flow — From Browser to Response

### Flow 1: Creating an Employee via the Browser Form

```
STEP 1: User opens browser and navigates to /register
─────────────────────────────────────────────────────

Browser  ──GET /register──►  Tomcat  ──►  DispatcherServlet
                                                │
                                    Finds EmployeeController.showRegistrationForm()
                                                │
                                    Method returns "employeeForm" (view name)
                                                │
                                    ViewResolver: "employeeForm" → /WEB-INF/views/employeeForm.jsp
                                                │
Browser  ◄──HTML page with form──  JSP renders HTML


STEP 2: User fills in the form and clicks Submit
────────────────────────────────────────────────

JavaScript builds JSON from form fields:
{ "name": "John", "email": "john@example.com", "contactNumber": "1234567890", "position": "Dev" }

Browser  ──POST /api/register──►  Tomcat  ──►  DispatcherServlet
         (JSON body)                                  │
                                         Jackson DESERIALIZES JSON
                                         into Employee object
                                         (DATA BINDING)
                                                      │
                                         @Valid triggers
                                         Hibernate Validator
                                         (VALIDATION)
                                                      │
                                         ┌────────────┴────────────┐
                                         │                         │
                                    All fields valid          Some fields invalid
                                         │                         │
                                    EmployeeController        BindingResult has errors
                                    calls EmployeeService           │
                                    .registerEmployee()       buildErrorResponse()
                                         │                    returns 400 + error JSON
                                    Service creates                 │
                                    Employee, assigns ID      Browser JavaScript
                                    stores in HashMap         shows errors under fields
                                         │
                                    Controller returns
                                    200 + success JSON
                                         │
                                    Browser JavaScript
                                    redirects to /register/summary


STEP 3: Browser loads the summary page
───────────────────────────────────────

Browser  ──GET /register/summary?name=John&email=...──►  DispatcherServlet
                                                                │
                                                    EmployeeController.showSummary()
                                                    reads @RequestParam values
                                                    creates Employee, adds to Model
                                                    returns "employeeSummary" (view name)
                                                                │
                                                    ViewResolver: → /WEB-INF/views/employeeSummary.jsp
                                                                │
Browser  ◄──HTML page with employee details──  JSP renders ${employee.name}, etc.
```

### Flow 2: Using the REST API Directly (CURL / Postman)

```
CREATE:
CURL/Postman  ──POST /api/employees (JSON)──►  Jackson deserializes → @Valid validates
                                                       │
                                            ┌──────────┴──────────┐
                                        Valid data            Invalid data
                                            │                     │
                                     Service creates         400 Bad Request
                                     Employee + stores       + validation errors
                                            │
                                     200 OK + employee JSON

READ ALL:
CURL/Postman  ──GET /api/employees──►  Service returns all employees
                                              │
                                       200 OK + JSON array

READ ONE:
CURL/Postman  ──GET /api/employees/1──►  Service looks up ID=1
                                              │
                                    ┌─────────┴─────────┐
                                  Found              Not found
                                    │                    │
                              200 OK + employee    404 Not Found

UPDATE:
CURL/Postman  ──PUT /api/employees/1 (JSON)──►  Validates → looks up ID=1
                                                       │
                                            ┌──────────┴──────────┐
                                     Found + valid data      Not found or invalid
                                            │                     │
                                     Updates employee        404 or 400
                                     200 OK + updated

DELETE:
CURL/Postman  ──DELETE /api/employees/1──►  Service removes ID=1
                                                  │
                                        ┌─────────┴─────────┐
                                      Found              Not found
                                        │                    │
                                  200 OK + success     404 Not Found
```

---

## Testing the API

### Testing with Web Browser

1. **Build and deploy** the application:
   ```
   mvn clean package
   ```
   Deploy `target/SpringMvcHelloWorld.war` to Tomcat.

2. **Open the form** in a browser:
   ```
   http://localhost:8080/SpringMvcHelloWorld/register
   ```

3. **Open browser Developer Tools** (F12) and go to the **Network** tab.

4. **Fill in the form** and click Submit.

5. **Inspect the network activity:**
   - You will see a POST request to `/api/register`
   - Click on it to see:
     - **Request Headers:** `Content-Type: application/json`
     - **Request Payload:** The JSON data sent from the form
     - **Response:** The JSON response from the server

6. **Test validation** by submitting with empty fields or invalid data and observe the error messages displayed under each field.

### Testing with CURL

#### Create an Employee (Valid Data)

```bash
curl -X POST http://localhost:8080/SpringMvcHelloWorld/api/employees \
  -H "Content-Type: application/json" \
  -d '{"name":"John Doe","email":"john@example.com","contactNumber":"1234567890","position":"Developer"}'
```

**Expected Response (200 OK):**
```json
{
    "status": "success",
    "message": "Employee registered successfully",
    "employee": {
        "id": 1,
        "name": "John Doe",
        "email": "john@example.com",
        "contactNumber": "1234567890",
        "position": "Developer"
    }
}
```

#### Create an Employee (Invalid Data — Validation Errors)

```bash
curl -X POST http://localhost:8080/SpringMvcHelloWorld/api/employees \
  -H "Content-Type: application/json" \
  -d '{"name":"","email":"invalid-email","contactNumber":"123","position":""}'
```

**Expected Response (400 Bad Request):**
```json
{
    "status": "error",
    "errors": {
        "name": "Name is required",
        "email": "Email must be a valid email address",
        "contactNumber": "Contact number must be exactly 10 digits",
        "position": "Position is required"
    }
}
```

#### Get All Employees

```bash
curl http://localhost:8080/SpringMvcHelloWorld/api/employees
```

**Expected Response (200 OK):**
```json
{
    "status": "success",
    "count": 1,
    "employees": [
        {
            "id": 1,
            "name": "John Doe",
            "email": "john@example.com",
            "contactNumber": "1234567890",
            "position": "Developer"
        }
    ]
}
```

#### Get a Single Employee by ID

```bash
curl http://localhost:8080/SpringMvcHelloWorld/api/employees/1
```

**Expected Response (200 OK):**
```json
{
    "status": "success",
    "employee": {
        "id": 1,
        "name": "John Doe",
        "email": "john@example.com",
        "contactNumber": "1234567890",
        "position": "Developer"
    }
}
```

#### Get a Non-Existent Employee (404 Error)

```bash
curl http://localhost:8080/SpringMvcHelloWorld/api/employees/999
```

**Expected Response (404 Not Found):**
```json
{
    "status": "error",
    "message": "Employee not found with id: 999"
}
```

#### Update an Employee

```bash
curl -X PUT http://localhost:8080/SpringMvcHelloWorld/api/employees/1 \
  -H "Content-Type: application/json" \
  -d '{"name":"Jane Doe","email":"jane@example.com","contactNumber":"9876543210","position":"Manager"}'
```

**Expected Response (200 OK):**
```json
{
    "status": "success",
    "message": "Employee updated successfully",
    "employee": {
        "id": 1,
        "name": "Jane Doe",
        "email": "jane@example.com",
        "contactNumber": "9876543210",
        "position": "Manager"
    }
}
```

#### Delete an Employee

```bash
curl -X DELETE http://localhost:8080/SpringMvcHelloWorld/api/employees/1
```

**Expected Response (200 OK):**
```json
{
    "status": "success",
    "message": "Employee deleted successfully"
}
```

### Testing with Postman

#### Step-by-Step Postman Guide

**1. Create Employee:**
- Method: `POST`
- URL: `http://localhost:8080/SpringMvcHelloWorld/api/employees`
- Go to **Body** tab → select **raw** → select **JSON** from the dropdown
- Enter:
  ```json
  {
      "name": "John Doe",
      "email": "john@example.com",
      "contactNumber": "1234567890",
      "position": "Developer"
  }
  ```
- Click **Send**
- Observe the 200 OK response with the created employee (including the auto-generated `id`)

**2. Test Validation Errors:**
- Same setup as above, but with invalid data:
  ```json
  {
      "name": "",
      "email": "not-valid",
      "contactNumber": "123",
      "position": ""
  }
  ```
- Click **Send**
- Observe the 400 Bad Request response with field-specific error messages

**3. Get All Employees:**
- Method: `GET`
- URL: `http://localhost:8080/SpringMvcHelloWorld/api/employees`
- Click **Send**

**4. Get Single Employee:**
- Method: `GET`
- URL: `http://localhost:8080/SpringMvcHelloWorld/api/employees/1`
- Click **Send**

**5. Update Employee:**
- Method: `PUT`
- URL: `http://localhost:8080/SpringMvcHelloWorld/api/employees/1`
- Body (raw JSON):
  ```json
  {
      "name": "Jane Doe",
      "email": "jane@example.com",
      "contactNumber": "9876543210",
      "position": "Manager"
  }
  ```
- Click **Send**

**6. Delete Employee:**
- Method: `DELETE`
- URL: `http://localhost:8080/SpringMvcHelloWorld/api/employees/1`
- Click **Send**

---

## Common Mistakes & Troubleshooting

This section covers errors students commonly encounter and how to fix them.

### Mistake 1: Missing No-Argument Constructor in Employee.java

**Error:**
```
com.fasterxml.jackson.databind.exc.InvalidDefinitionException:
Cannot construct instance of `com.example.model.Employee`
(no Creators, like default constructor, exist)
```

**Cause:** Jackson needs a no-arg constructor to create the Employee object before calling setters.

**Fix:** Add an empty constructor:
```java
public Employee() { }
```

### Mistake 2: Missing `Content-Type: application/json` Header

**Error:**
```
HTTP 415 Unsupported Media Type
```

**Cause:** When sending a POST/PUT request, you must include the header `Content-Type: application/json`. Without it, Spring doesn't know the body is JSON and cannot invoke Jackson.

**Fix:** In CURL, add `-H "Content-Type: application/json"`. In Postman, select "raw" and "JSON" in the Body tab (Postman adds the header automatically).

### Mistake 3: `BindingResult` Not Immediately After `@Valid` Parameter

**Error:**
```
java.lang.IllegalStateException: An Errors/BindingResult argument is expected
to be declared immediately after the model attribute
```

**Cause:** Spring requires `BindingResult` to be the very next parameter after the `@Valid` parameter.

**Wrong:**
```java
public ResponseEntity<?> create(@Valid @RequestBody Employee emp, Model model, BindingResult result)
```

**Correct:**
```java
public ResponseEntity<?> create(@Valid @RequestBody Employee emp, BindingResult result)
```

### Mistake 4: Missing Jackson Dependency

**Error:**
```
HTTP 406 Not Acceptable
```
Or the response comes back as empty/HTML instead of JSON.

**Cause:** Jackson is not on the classpath. Without it, Spring cannot convert Java objects to JSON.

**Fix:** Add `jackson-databind` to `pom.xml` and rebuild.

### Mistake 5: Missing Hibernate Validator Dependency

**Symptom:** Validation annotations (`@NotBlank`, `@Email`, `@Pattern`) are silently ignored. Invalid data passes through without errors.

**Cause:** The annotations are just interfaces. Without Hibernate Validator, there is no engine to actually perform the validation checks.

**Fix:** Add `hibernate-validator` to `pom.xml` and rebuild.

### Mistake 6: JSON Field Names Don't Match POJO Field Names

**Symptom:** The Employee object is created but all fields are `null`.

**Cause:** Jackson matches JSON keys to Java setter methods. If the JSON has `"contact_number"` but the POJO has `contactNumber` (setter: `setContactNumber`), Jackson can't match them.

**Fix:** Ensure JSON field names exactly match Java field names:
```json
{"contactNumber": "1234567890"}   ← CORRECT (matches Java field name)
{"contact_number": "1234567890"}  ← WRONG (no matching setter)
```

### Mistake 7: `@ResponseBody` Missing on API Methods

**Symptom:** Instead of getting JSON, the browser shows a 404 error (Spring tries to find a JSP view with the name of your Map).

**Cause:** Without `@ResponseBody`, Spring treats the return value as a **view name**, not as data to serialize to JSON.

**Fix:** Add `@ResponseBody` to every API method, or use `@RestController` instead of `@Controller` (which adds `@ResponseBody` to all methods automatically).

### Mistake 8: Using `@NotNull` Instead of `@NotBlank`

**Symptom:** Empty strings `""` pass validation when they shouldn't.

**Cause:** `@NotNull` only checks for `null`, not empty strings. A user submitting `""` passes `@NotNull`.

**Fix:** Use `@NotBlank` for required text fields — it rejects `null`, empty strings `""`, and whitespace-only strings `"   "`.

---

## Student Exercises

### Exercise 1: Add a New Field (Beginner)

**Task:** Add a `department` field to the Employee registration.

**Steps:**
1. Add a `private String department;` field to `Employee.java` with `@NotBlank` validation
2. Add getter and setter methods
3. Update the parameterized constructor
4. Update `EmployeeService.registerEmployee()` to accept the department parameter
5. Update all controller methods that create/update employees
6. Add an input field in `employeeForm.jsp`
7. Add a row in `employeeSummary.jsp`

**Test:** Submit with and without the department field to verify validation works.

### Exercise 2: Add Custom Validation (Intermediate)

**Task:** Add a `salary` field (Double) that must be between 30000 and 500000.

**Hints:**
- Use `@Min(value = 30000, message = "Salary must be at least 30,000")` and `@Max(value = 500000, message = "Salary must not exceed 500,000")`
- Import from `jakarta.validation.constraints.Min` and `jakarta.validation.constraints.Max`
- Use `@NotNull` instead of `@NotBlank` (since `@NotBlank` is only for Strings)

### Exercise 3: Add a Search Endpoint (Intermediate)

**Task:** Add a `GET /api/employees/search?name=John` endpoint that searches employees by name (partial match, case-insensitive).

**Hints:**
- Use `@RequestParam("name")` to get the query parameter
- Filter the employee list using `String.toLowerCase().contains()`
- Return matching employees as JSON

### Exercise 4: Add `@RestController` Version (Advanced)

**Task:** Create a new `EmployeeRestController.java` using `@RestController` instead of `@Controller` and compare the differences.

**Key difference:** `@RestController` = `@Controller` + `@ResponseBody` on every method. You don't need to add `@ResponseBody` to each method.

### Exercise 5: Handle Duplicate Email (Advanced)

**Task:** Prevent registering two employees with the same email address. Return a meaningful error message.

**Hints:**
- Add a method to `EmployeeService` that checks if an email already exists
- Check before registering in the controller
- Return a 409 Conflict status: `ResponseEntity.status(409).body(response)`

---

## Key Terminology Glossary

| Term | Definition |
|------|-----------|
| **POJO** | Plain Old Java Object — a simple Java class with fields, constructor, getters, and setters. No special framework inheritance required |
| **REST API** | A set of URL endpoints that accept HTTP requests and return data (usually JSON). Follows conventions for CRUD operations |
| **CRUD** | Create, Read, Update, Delete — the four basic operations for managing data |
| **JSON** | JavaScript Object Notation — a lightweight data format used for communication between client and server |
| **Data Binding** | The automatic process of converting JSON request data into a Java object |
| **Serialization** | Converting a Java object to JSON (for responses) |
| **Deserialization** | Converting JSON to a Java object (for requests) |
| **Bean Validation** | A standard way to add validation rules to Java objects using annotations |
| **DispatcherServlet** | Spring's front controller — receives all requests and routes them to the correct handler |
| **Dependency Injection** | Spring automatically creates and provides objects (beans) to the classes that need them, instead of classes creating objects themselves |
| **`@Autowired`** | Tells Spring to inject a dependency (like EmployeeService) automatically |
| **`@Valid`** | Triggers validation on the annotated parameter |
| **`BindingResult`** | Holds validation errors after `@Valid` is processed |
| **`ResponseEntity`** | A wrapper that lets you control HTTP status code, headers, and body of the response |
| **`@RequestBody`** | Tells Spring to convert the HTTP request body (JSON) into a Java object |
| **`@ResponseBody`** | Tells Spring to convert the Java return value into JSON for the HTTP response |
| **`@PathVariable`** | Extracts a value from the URL path (e.g., `{id}` from `/api/employees/{id}`) |
| **`@RequestParam`** | Extracts a value from the URL query string (e.g., `name` from `?name=John`) |
| **Thread-safe** | Can be safely used by multiple threads (concurrent requests) simultaneously without data corruption |
| **`ConcurrentHashMap`** | A thread-safe version of `HashMap` |
| **`AtomicLong`** | A thread-safe long counter that supports atomic increment operations | -->
