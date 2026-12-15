package com.starcompara.dao;

import com.starcompara.config.HibernateUtil;
import com.starcompara.model.Producto;
import org.hibernate.Session;
import org.hibernate.Transaction;

import java.util.List;

public class ProductoDAO {

    public List<Producto> listarTodos() {
        try (Session session = HibernateUtil.getSessionFactory().openSession()) {
            return session.createQuery(
                    "SELECT DISTINCT p FROM Producto p " +
                    "LEFT JOIN FETCH p.categoria " +
                    "LEFT JOIN FETCH p.ofertas o " +
                    "LEFT JOIN FETCH o.tienda " +
                    "ORDER BY p.nombre ASC",
                    Producto.class
            ).list();
        }
    }

    public List<Producto> buscarPorNombre(String texto) {
        try (Session session = HibernateUtil.getSessionFactory().openSession()) {
            return session.createQuery(
                    "SELECT DISTINCT p FROM Producto p " +
                    "LEFT JOIN FETCH p.categoria " +
                    "LEFT JOIN FETCH p.ofertas o " +
                    "LEFT JOIN FETCH o.tienda " +
                    "WHERE LOWER(p.nombre) LIKE LOWER(:patron) " +
                    "ORDER BY p.nombre ASC",
                    Producto.class
            ).setParameter("patron", "%" + texto + "%")
             .list();
        }
    }

    public List<Producto> listarPorCategoria(Long categoriaId) {
        try (Session session = HibernateUtil.getSessionFactory().openSession()) {
            return session.createQuery(
                    "SELECT DISTINCT p FROM Producto p " +
                    "LEFT JOIN FETCH p.categoria c " +
                    "LEFT JOIN FETCH p.ofertas o " +
                    "LEFT JOIN FETCH o.tienda " +
                    "WHERE c.id = :catId " +
                    "ORDER BY p.nombre ASC",
                    Producto.class
            ).setParameter("catId", categoriaId)
             .list();
        }
    }

    public Producto buscarPorId(Long id) {
        try (Session session = HibernateUtil.getSessionFactory().openSession()) {
            return session.createQuery(
                    "SELECT p FROM Producto p " +
                    "LEFT JOIN FETCH p.categoria " +
                    "LEFT JOIN FETCH p.ofertas o " +
                    "LEFT JOIN FETCH o.tienda " +
                    "WHERE p.id = :id",
                    Producto.class
            ).setParameter("id", id)
             .uniqueResult();
        }
    }

    public void guardar(Producto producto) {
//        Transaction tx = null;
//        try (Session session = HibernateUtil.getSessionFactory().openSession()) {
//            tx = session.beginTransaction();
//            session.persist(producto);
//            tx.commit();
//        } catch (Exception e) {
//            if (tx != null && tx.isActive()) tx.rollback();
//            throw e;
//        }
    }
}