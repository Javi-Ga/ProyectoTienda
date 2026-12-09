package com.starcompara.controlador;

import com.starcompara.dao.OfertaDAO;
import com.starcompara.dao.ProductoDAO;
import com.starcompara.model.Oferta;
import com.starcompara.model.Producto;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import java.io.IOException;
import java.util.List;

@WebServlet("/detalle")
public class DetalleServlet extends HttpServlet {

    private final ProductoDAO productoDAO = new ProductoDAO();
    private final OfertaDAO ofertaDAO = new OfertaDAO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String idParam = request.getParameter("id");

        if (idParam == null || idParam.trim().isEmpty()) {
            response.sendRedirect(request.getContextPath() + "/catalogo");
            return;
        }

        try {
            Long productoId = Long.parseLong(idParam.trim());
            Producto producto = productoDAO.buscarPorId(productoId);

            if (producto == null) {
                response.sendRedirect(request.getContextPath() + "/catalogo?error=no_encontrado");
                return;
            }

            List<Oferta> ofertas = ofertaDAO.listarPorProductoOrdenadasPorPrecio(productoId);

            request.setAttribute("producto", producto);
            request.setAttribute("ofertas", ofertas);
            request.getRequestDispatcher("/detalle.jsp").forward(request, response);

        } catch (NumberFormatException e) {
            response.sendRedirect(request.getContextPath() + "/catalogo?error=id_invalido");
        }
    }
}