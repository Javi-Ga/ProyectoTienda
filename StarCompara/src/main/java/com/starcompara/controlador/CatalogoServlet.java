package com.starcompara.controlador;


import com.starcompara.dao.ProductoDAO;
import com.starcompara.model.Producto;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import java.io.IOException;
import java.util.List;

@WebServlet("/catalogo")
public class CatalogoServlet extends HttpServlet {

    private final ProductoDAO productoDAO = new ProductoDAO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String busqueda = request.getParameter("q");
        String categoriaParam = request.getParameter("categoriaId");

        List<Producto> productos;

        if (busqueda != null && !busqueda.trim().isEmpty()) {
            productos = productoDAO.buscarPorNombre(busqueda.trim());
        } else if (categoriaParam != null && !categoriaParam.isEmpty()) {
            try {
                Long categoriaId = Long.parseLong(categoriaParam);
                productos = productoDAO.listarPorCategoria(categoriaId);
            } catch (NumberFormatException e) {
                productos = productoDAO.listarTodos();
            }
        } else {
            productos = productoDAO.listarTodos();
        }

        request.setAttribute("productos", productos);
        request.setAttribute("busquedaActual", busqueda);
        request.getRequestDispatcher("/catalogo.jsp").forward(request, response);
    }
}
