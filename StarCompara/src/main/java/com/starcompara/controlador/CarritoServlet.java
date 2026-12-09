package com.starcompara.controlador;

import com.starcompara.dao.OfertaDAO;
import com.starcompara.model.Oferta;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;
import java.math.BigDecimal;
import java.util.LinkedHashMap;
import java.util.Map;

@WebServlet("/carrito")
public class CarritoServlet extends HttpServlet {

    private final OfertaDAO ofertaDAO = new OfertaDAO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession();
        Map<Long, Integer> carrito = obtenerCarrito(session);

        Map<Oferta, Integer> itemsDetalle = new LinkedHashMap<>();
        BigDecimal total = BigDecimal.ZERO;

        for (Map.Entry<Long, Integer> entry : carrito.entrySet()) {
            Oferta oferta = ofertaDAO.buscarPorId(entry.getKey());
            if (oferta != null) {
                int cantidad = entry.getValue();
                itemsDetalle.put(oferta, cantidad);

                BigDecimal precio = BigDecimal.valueOf(oferta.getPrecio());
                total = total.add(precio.multiply(BigDecimal.valueOf(cantidad)));
            }
        }

        request.setAttribute("itemsCarrito", itemsDetalle);
        request.setAttribute("totalCarrito", total);
        request.getRequestDispatcher("/carrito.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        request.setCharacterEncoding("UTF-8");
        HttpSession session = request.getSession();
        Map<Long, Integer> carrito = obtenerCarrito(session);

        String accion = request.getParameter("accion");
        String ofertaIdParam = request.getParameter("ofertaId");

        if ("vaciar".equals(accion)) {
            carrito.clear();
            session.setAttribute("carrito", carrito);
            response.sendRedirect(request.getContextPath() + "/carrito");
            return;
        }

        if (ofertaIdParam != null) {
            try {
                Long ofertaId = Long.parseLong(ofertaIdParam);

                if ("eliminar".equals(accion)) {
                    carrito.remove(ofertaId);
                } else {
                    int cantidad = 1;
                    String cantidadParam = request.getParameter("cantidad");
                    if (cantidadParam != null && !cantidadParam.isEmpty()) {
                        cantidad = Math.max(1, Integer.parseInt(cantidadParam));
                    }

                    Oferta oferta = ofertaDAO.buscarPorId(ofertaId);
                    if (oferta != null && oferta.getStock() > 0) {
                        int actual = carrito.getOrDefault(ofertaId, 0);
                        int nuevaCantidad = "actualizar".equals(accion) ? cantidad : actual + cantidad;
                        carrito.put(ofertaId, Math.min(nuevaCantidad, oferta.getStock()));
                    }
                }
            } catch (NumberFormatException ignored) {
            }
        }

        session.setAttribute("carrito", carrito);
        response.sendRedirect(request.getContextPath() + "/carrito");
    }

    @SuppressWarnings("unchecked")
    private Map<Long, Integer> obtenerCarrito(HttpSession session) {
        Map<Long, Integer> carrito = (Map<Long, Integer>) session.getAttribute("carrito");
        if (carrito == null) {
            carrito = new LinkedHashMap<>();
            session.setAttribute("carrito", carrito);
        }
        return carrito;
    }
}