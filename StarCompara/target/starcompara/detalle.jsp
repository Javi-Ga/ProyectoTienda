<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="java.util.List" %>
<%@ page import="com.starcompara.model.Producto" %>
<%@ page import="com.starcompara.model.Oferta" %>
<%
    Producto producto = (Producto) request.getAttribute("producto");
    List<Oferta> ofertas = (List<Oferta>) request.getAttribute("ofertas");
%>
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <title><%= producto != null ? producto.getNombre() : "Detalle" %> - StarCompara</title>
</head>
<body>
    <nav>
        <a href="<%= request.getContextPath() %>/">Inicio</a> |
        <a href="<%= request.getContextPath() %>/catalogo">Catálogo</a> |
        <a href="<%= request.getContextPath() %>/carrito">Carrito</a>
    </nav>
    <hr>

    <% if (producto == null) { %>
        <p>Producto no encontrado.</p>
    <% } else { %>
        <h1><%= producto.getNombre() %></h1>
        <p><strong>Categoría:</strong> <%= producto.getCategoria() != null ? producto.getCategoria().getNombre() : "-" %></p>
        <p><%= producto.getDescripcion() != null ? producto.getDescripcion() : "" %></p>

        <h2>Comparativa de Ofertas</h2>
        <% if (ofertas == null || ofertas.isEmpty()) { %>
            <p>Actualmente no hay ofertas disponibles para este producto.</p>
        <% } else { %>
            <table border="1" cellpadding="6" cellspacing="0">
                <thead>
                    <tr>
                        <th>Tienda</th>
                        <th>Precio</th>
                        <th>Stock</th>
                        <th>Enlace</th>
                        <th>Comprar</th>
                    </tr>
                </thead>
                <tbody>
                    <% for (Oferta o : ofertas) { %>
                        <tr>
                            <td><%= o.getTienda() != null ? o.getTienda().getNombre() : "Tienda" %></td>
                            <td><strong><%= o.getPrecio() %> €</strong></td>
                            <td><%= o.getStock() %> uds.</td>
                            <td>
                                <% if (o.getUrlOferta() != null && !o.getUrlOferta().isBlank()) { %>
                                    <a href="<%= o.getUrlOferta() %>" target="_blank">Ir a tienda</a>
                                <% } else { %>
                                    -
                                <% } %>
                            </td>
                            <td>
                                <% if (o.getStock() != null && o.getStock() > 0) { %>
                                    <form action="<%= request.getContextPath() %>/carrito" method="post" style="margin:0;">
                                        <input type="hidden" name="accion" value="agregar">
                                        <input type="hidden" name="ofertaId" value="<%= o.getId() %>">
                                        <input type="number" name="cantidad" value="1" min="1" max="<%= o.getStock() %>" style="width:50px;">
                                        <button type="submit">Añadir al carrito</button>
                                    </form>
                                <% } else { %>
                                    <span>Agotado</span>
                                <% } %>
                            </td>
                        </tr>
                    <% } %>
                </tbody>
            </table>
        <% } %>
    <% } %>
</body>
</html>