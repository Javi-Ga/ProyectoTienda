<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="java.util.List" %>
<%@ page import="com.starcompara.model.LineaPedido" %>
<%
    List<LineaPedido> itemsCarrito = (List<LineaPedido>) request.getAttribute("itemsCarrito");
    Object totalCarrito = request.getAttribute("totalCarrito");
%>
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <title>Carrito - StarCompara</title>
</head>
<body>
    <nav>
        <a href="<%= request.getContextPath() %>/">Inicio</a> |
        <a href="<%= request.getContextPath() %>/catalogo">Catálogo</a> |
        <a href="<%= request.getContextPath() %>/carrito">Carrito</a>
    </nav>
    <hr>

    <h1>Tu Carrito de Compra</h1>

    <% if (itemsCarrito == null || itemsCarrito.isEmpty()) { %>
        <p>El carrito está vacío.</p>
        <a href="<%= request.getContextPath() %>/catalogo">Explorar productos</a>
    <% } else { %>
        <table border="1" cellpadding="6" cellspacing="0">
            <thead>
                <tr>
                    <th>Producto</th>
                    <th>Tienda</th>
                    <th>Precio Unitario</th>
                    <th>Cantidad</th>
                    <th>Subtotal</th>
                    <th>Acción</th>
                </tr>
            </thead>
            <tbody>
                <% for (LineaPedido item : itemsCarrito) { %>
                    <tr>
                        <td><%= item.getOferta().getProducto().getNombre() %></td>
                        <td><%= item.getOferta().getTienda().getNombre() %></td>
                        <td><%= item.getPrecioUnitario() %> €</td>
                        <td><%= item.getCantidad() %></td>
                        <td><strong><%= item.getSubtotal() %> €</strong></td>
                        <td>
                            <form action="<%= request.getContextPath() %>/carrito" method="post" style="margin:0;">
                                <input type="hidden" name="accion" value="eliminar">
                                <input type="hidden" name="ofertaId" value="<%= item.getOferta().getId() %>">
                                <button type="submit">Quitar</button>
                            </form>
                        </td>
                    </tr>
                <% } %>
            </tbody>
        </table>

        <h3>Total: <%= totalCarrito != null ? totalCarrito : "0.00" %> €</h3>

        <form action="<%= request.getContextPath() %>/pedido" method="post">
            <button type="submit">Confirmar Pedido</button>
        </form>
    <% } %>
</body>
</html>