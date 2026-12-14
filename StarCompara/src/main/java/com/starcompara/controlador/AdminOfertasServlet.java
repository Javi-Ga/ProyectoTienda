package com.starcompara.controlador;

import com.starcompara.dao.OfertaDAO;
import com.starcompara.dao.ProductoDAO;
import com.starcompara.model.Oferta;
import com.starcompara.model.Producto;
import com.starcompara.model.Tienda;
import com.starcompara.model.Usuario;
import jakarta.persistence.OptimisticLockException;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;
import java.math.BigDecimal;
import java.util.List;

@WebServlet("/admin/ofertas")
public class AdminOfertasServlet extends HttpServlet {

    private final OfertaDAO ofertaDAO = new OfertaDAO();
    private final ProductoDAO productoDAO = new ProductoDAO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        Usuario admin = obtenerAdminLogueado(request);
        if (admin == null || admin.getTienda() == null) {
            response.sendRedirect(request.getContextPath() + "/login");
            return;
        }

        Long tiendaId = admin.getTienda().getId();
        String accion = request.getParameter("accion");

        if ("editar".equals(accion)) {
            Long ofertaId = parseLong(request.getParameter("id"));
            Oferta oferta = (ofertaId != null) ? ofertaDAO.buscarPorId(ofertaId) : null;

            if (oferta == null || !oferta.getTienda().getId().equals(tiendaId)) {
                response.sendRedirect(request.getContextPath() + "/admin/ofertas?error=no_autorizado");
                return;
            }
            request.setAttribute("ofertaEditar", oferta);
        }

        List<Oferta> misOfertas = ofertaDAO.listarPorTienda(tiendaId);
        List<Producto> catalogoProductos = productoDAO.listarTodos();

        request.setAttribute("tienda", admin.getTienda());
        request.setAttribute("ofertas", misOfertas);
        request.setAttribute("productos", catalogoProductos);
        request.getRequestDispatcher("/admin/panel_ofertas.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        request.setCharacterEncoding("UTF-8");
        Usuario admin = obtenerAdminLogueado(request);
        if (admin == null || admin.getTienda() == null) {
            response.sendRedirect(request.getContextPath() + "/login");
            return;
        }

        Tienda miTienda = admin.getTienda();
        String accion = request.getParameter("accion");

        try {
            if ("crear".equals(accion)) {
                Long productoId = parseLong(request.getParameter("productoId"));
                BigDecimal precio = new BigDecimal(request.getParameter("precio"));
                int stock = Integer.parseInt(request.getParameter("stock"));
                String urlOferta = request.getParameter("urlOferta");

                if (productoId == null || precio.compareTo(BigDecimal.ZERO) < 0 || stock < 0) {
                    response.sendRedirect(request.getContextPath() + "/admin/ofertas?error=datos_invalidos");
                    return;
                }

                Producto producto = productoDAO.buscarPorId(productoId);
                if (producto != null) {
                    Oferta nueva = new Oferta();
                    nueva.setProducto(producto);
                    nueva.setTienda(miTienda);
                    nueva.setPrecio(precio.doubleValue());
                    nueva.setStock(stock);
                    nueva.setUrlOferta(urlOferta);

                    ofertaDAO.guardar(nueva);
                }
                response.sendRedirect(request.getContextPath() + "/admin/ofertas?ok=creada");

            } else if ("actualizar".equals(accion)) {
                Long ofertaId = parseLong(request.getParameter("ofertaId"));
                BigDecimal precio = new BigDecimal(request.getParameter("precio"));
                int stock = Integer.parseInt(request.getParameter("stock"));
                String urlOferta = request.getParameter("urlOferta");

                Oferta oferta = (ofertaId != null) ? ofertaDAO.buscarPorId(ofertaId) : null;
                if (oferta == null || !oferta.getTienda().getId().equals(miTienda.getId())) {
                    response.sendRedirect(request.getContextPath() + "/admin/ofertas?error=no_autorizado");
                    return;
                }

                oferta.setPrecio(precio.doubleValue());
                oferta.setStock(stock);
                oferta.setUrlOferta(urlOferta);

                ofertaDAO.actualizar(oferta);
                response.sendRedirect(request.getContextPath() + "/admin/ofertas?ok=actualizada");

            } else if ("eliminar".equals(accion)) {
                Long ofertaId = parseLong(request.getParameter("ofertaId"));
                Oferta oferta = (ofertaId != null) ? ofertaDAO.buscarPorId(ofertaId) : null;

                if (oferta != null && oferta.getTienda().getId().equals(miTienda.getId())) {
                    ofertaDAO.eliminar(ofertaId);
                    response.sendRedirect(request.getContextPath() + "/admin/ofertas?ok=eliminada");
                } else {
                    response.sendRedirect(request.getContextPath() + "/admin/ofertas?error=no_autorizado");
                }
            } else {
                response.sendRedirect(request.getContextPath() + "/admin/ofertas");
            }
        } catch (OptimisticLockException e) {
            response.sendRedirect(request.getContextPath() + "/admin/ofertas?error=concurrencia");
        } catch (Exception e) {
            response.sendRedirect(request.getContextPath() + "/admin/ofertas?error=operacion_fallida");
        }
    }

    private Usuario obtenerAdminLogueado(HttpServletRequest request) {
        HttpSession session = request.getSession(false);
        if (session == null) return null;
        return (Usuario) session.getAttribute("usuarioLogueado");
    }

    private Long parseLong(String valor) {
        try {
            return (valor != null && !valor.isBlank()) ? Long.parseLong(valor.trim()) : null;
        } catch (NumberFormatException e) {
            return null;
        }
    }
}