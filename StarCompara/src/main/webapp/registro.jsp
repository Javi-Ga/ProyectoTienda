<%@ page contentType="text/html;charset=UTF-8" %>
<html>
<head><title>Registro</title></head>
<body>
<h2>Registro</h2>
<% if (request.getAttribute("error") != null) { %>
<p style="color:red"><%= request.getAttribute("error") %></p>
<% } %>
<form action="<%= request.getContextPath() %>/registro" method="post">
    Nombre: <input type="text" name="nombre" required><br>
    Email: <input type="email" name="email" required><br>
    Contraseña: <input type="password" name="password" required><br>
    <button type="submit">Registrarse</button>
</form>
<a href="<%= request.getContextPath() %>/login">Ya tengo cuenta</a>
</body>
</html>
