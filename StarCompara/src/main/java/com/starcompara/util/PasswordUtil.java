package com.starcompara.util;
import org.mindrot.jbcrypt.BCrypt;
public class PasswordUtil {

    // Genera un hash seguro con salt automático (al registrar al usuario)
    public static String hashPassword(String plainPassword) {
        return BCrypt.hashpw(plainPassword, BCrypt.gensalt(12));
    }

    // Verifica la contraseña ingresada contra el hash guardado en BD
    public static boolean checkPassword(String plainPassword, String hashedPassword) {
        if (hashedPassword == null || !hashedPassword.startsWith("$2a$")) {
            return false;
        }
        return BCrypt.checkpw(plainPassword, hashedPassword);
    }

}