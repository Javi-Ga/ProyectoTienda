package com.starcompara.controlador;

import com.starcompara.dao.UsuarioDAO;
import com.starcompara.model.Usuario;
import com.starcompara.util.PasswordUtil;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import org.mindrot.jbcrypt.BCrypt;

import java.io.IOException;

@WebServlet("/login")
public class LoginServlet extends HttpServlet {

    private final UsuarioDAO usuarioDAO = new UsuarioDAO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.getRequestDispatcher("/login.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");
        String email = request.getParameter("email");
        String password = request.getParameter("password");

        Usuario usuario = (email == null) ? null : usuarioDAO.buscarPorEmail(email);

// 2. Verificas con PasswordUtil (NUNCA desencriptes ni uses .equals)
        if (usuario != null && PasswordUtil.verificar(password, usuario.getPassword())) {
            // ¡Login correcto!
        } else {
            // Contraseña incorrecta
        }


        if (usuario != null && password != null && BCrypt.checkpw(password, usuario.getPassword())) {
            HttpSession session = request.getSession();
            session.setAttribute("usuario", usuario); // usuario autenticado en sesión

            if (usuario.getRol() == Usuario.Rol.ADMIN) {
                response.sendRedirect(request.getContextPath() + "/admin/");
            } else {
                response.sendRedirect(request.getContextPath() + "/");
            }
        } else {
            request.setAttribute("error", "Email o contraseña incorrectos");
            request.getRequestDispatcher("/login.jsp").forward(request, response);
        }
    }
}
