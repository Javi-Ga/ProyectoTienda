package com.starcompara.controlador;

import com.starcompara.dao.UsuarioDAO;
import com.starcompara.util.PasswordUtil;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import java.io.IOException;

@WebServlet("/login")
public class LoginServelet extends HttpServlet {

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String username = request.getParameter("username");
        String password = request.getParameter("password");

        // 1. Buscar el hash de la contraseña del usuario en tu base de datos
       // String storedHash = UsuarioDAO.obtenerHashPorUsuario(username);

        // 2. Validar credenciales
     //   if (storedHash != null && PasswordUtil.checkPassword(password, storedHash)) {

            // Prevenir Session Fixation: invalidar sesión anterior si existe
            HttpSession oldSession = request.getSession(false);
            if (oldSession != null) {
                oldSession.invalidate();
            }


            // Crear nueva sesión y guardar datos mínimos del usuario
            HttpSession newSession = request.getSession(true);
            newSession.setAttribute("usuario", username);
            newSession.setMaxInactiveInterval(30 * 60); // Expira en 30 minutos

            response.sendRedirect("panel.jsp");
        } else {
            // Mensaje genérico para no revelar si falló el usuario o la clave
         //   request.setAttribute("error", "Credenciales inválidas");
         //   request.getRequestDispatcher("login.jsp").forward(request, response);
        }
    }
}
