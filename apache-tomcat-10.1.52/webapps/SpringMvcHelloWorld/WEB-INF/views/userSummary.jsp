<%@ page contentType="text/html;charset=UTF-8" %>
<!DOCTYPE html>
<html>
<head>
    <title>User Summary</title>
</head>
<body style="font-family: Arial; background:#ffe4ec; display:flex; justify-content:center; align-items:center; height:100vh;">

<div style="background:#fff0f5; padding:30px; border-radius:15px; width:350px; text-align:center;">

    <h2 style="color:#d63384;">Registration Successful 💕</h2>

    <p><strong>Username:</strong> ${user.username}</p>
    <p><strong>Email:</strong> ${user.email}</p>
    <p><strong>Password:</strong> ${user.password}</p>

    <a href="login" style="display:inline-block; margin-top:15px; padding:10px 20px; background:#ff69b4; color:white; border-radius:8px; text-decoration:none;">
        Go to Login
    </a>

</div>

</body>
</html>