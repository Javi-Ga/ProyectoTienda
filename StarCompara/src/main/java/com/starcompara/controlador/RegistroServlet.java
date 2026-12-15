package com.starcompara.controlador;

import com.starcompara.dao.UsuarioDAO;
import com.starcompara.model.Usuario;
import com.starcompara.util.PasswordUtil;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import org.mindrot.jbcrypt.BCrypt;

import java.io.IOException;

@WebServlet("/registro")
public class RegistroServlet extends HttpServlet {

    private final UsuarioDAO usuarioDAO = new UsuarioDAO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        request.getRequestDispatcher("/registro.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");
        String nombre = request.getParameter("nombre");
        String email = request.getParameter("email");
        String password = request.getParameter("password"); // Llega en texto plano

        Usuario nuevoUsuario = new Usuario();
        nuevoUsuario.setEmail(email);
        nuevoUsuario.setPassword(PasswordUtil.encriptar(password)); // <-- AQUÍ SE ENCRIPTA

        UsuarioDAO usuarioDAO = new UsuarioDAO();
        usuarioDAO.registrar(nuevoUsuario);


        if (nombre == null || nombre.isBlank() || email == null || email.isBlank() || password == null || password.isBlank()) {
            request.setAttribute("error", "Rellena todos los campos");
            request.getRequestDispatcher("/registro.jsp").forward(request, response);
            return;
        }

        if (usuarioDAO.existeEmail(email)) {
            request.setAttribute("error", "Ese email ya está registrado");
            request.getRequestDispatcher("/registro.jsp").forward(request, response);
            return;
        }

        Usuario usuario = new Usuario();
        usuario.setNombre(nombre);
        usuario.setEmail(email);
        usuario.setPassword(BCrypt.hashpw(password, BCrypt.gensalt())); // contraseña cifrada
        usuario.setRol(Usuario.Rol.CLIENTE);
        usuarioDAO.registrar(usuario);

        response.sendRedirect(request.getContextPath() + "/login");
    }
}
