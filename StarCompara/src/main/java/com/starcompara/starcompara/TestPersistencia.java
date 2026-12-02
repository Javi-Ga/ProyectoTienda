package com.starcompara.starcompara;

import com.starcompara.config.HibernateUtil;
import com.starcompara.model.Oferta;
import com.starcompara.model.Producto;
import org.hibernate.Session;

import java.util.List;

public class TestPersistencia {
    public static void main(String[] args) {
        System.out.println("=== Probando conexión del Hito 2 ===");
        try (Session session = HibernateUtil.getSessionFactory().openSession()) {
            
            // Consulta HQL para obtener productos cargando sus ofertas y tiendas
            List<Producto> productos = session.createQuery(
                "SELECT DISTINCT p FROM Producto p LEFT JOIN FETCH p.ofertas o LEFT JOIN FETCH o.tienda", 
                Producto.class
            ).list();

            System.out.println(" Conexión realizada con éxito. Total productos cargados: " + productos.size());
            
            for (Producto p : productos) {
                System.out.println("\n Producto: " + p.getNombre());
                for (Oferta o : p.getOfertas()) {
                    System.out.println(" Tienda: " + o.getTienda().getNombre() + 
                                       " | Precio: " + o.getPrecio() + "€ | Stock: " + o.getStock());
                }
            }
        } catch (Exception e) {
            System.err.println(" Error en la prueba de persistencia: " + e.getMessage());
            e.printStackTrace();
        } finally {
            HibernateUtil.shutdown();
        }
    }
}