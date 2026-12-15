package com.starcompara.dao;

import com.starcompara.config.HibernateUtil;
import com.starcompara.model.Oferta;
import org.hibernate.Session;
import org.hibernate.Transaction;

import java.util.List;

public class OfertaDAO {

    public List<Oferta> listarPorProductoOrdenadasPorPrecio(Long productoId) {
        try (Session session = HibernateUtil.getSessionFactory().openSession()) {
            return session.createQuery(
                    "SELECT o FROM Oferta o " +
                    "JOIN FETCH o.tienda " +
                    "JOIN FETCH o.producto " +
                    "WHERE o.producto.id = :prodId " +
                    "ORDER BY o.precio ASC",
                    Oferta.class
            ).setParameter("prodId", productoId)
             .list();
        }
    }

    public List<Oferta> listarPorTienda(Long tiendaId) {
        try (Session session = HibernateUtil.getSessionFactory().openSession()) {
            return session.createQuery(
                    "SELECT o FROM Oferta o " +
                    "JOIN FETCH o.producto p " +
                    "LEFT JOIN FETCH p.categoria " +
                    "WHERE o.tienda.id = :tiendaId " +
                    "ORDER BY p.nombre ASC",
                    Oferta.class
            ).setParameter("tiendaId", tiendaId)
             .list();
        }
    }

    public Oferta buscarPorId(Long id) {
        try (Session session = HibernateUtil.getSessionFactory().openSession()) {
            return session.createQuery(
                    "SELECT o FROM Oferta o " +
                    "JOIN FETCH o.producto " +
                    "JOIN FETCH o.tienda " +
                    "WHERE o.id = :id",
                    Oferta.class
            ).setParameter("id", id)
             .uniqueResult();
        }
    }

    public void guardar(Oferta oferta) {
//        Transaction tx = null;
//        try (Session session = HibernateUtil.getSessionFactory().openSession()) {
//            tx = session.beginTransaction();
//            session.persist(oferta);
//            tx.commit();
//        } catch (Exception e) {
//            if (tx != null && tx.isActive()) tx.rollback();
//            throw e;
//        }
    }

    public void actualizar(Oferta oferta) {
        Transaction tx = null;
        try (Session session = HibernateUtil.getSessionFactory().openSession()) {
            tx = session.beginTransaction();
            session.merge(oferta);
            tx.commit();
        } catch (Exception e) {
            if (tx != null && tx.isActive()) tx.rollback();
            throw e;
        }
    }

    public void eliminar(Long id) {
        Transaction tx = null;
        try (Session session = HibernateUtil.getSessionFactory().openSession()) {
            tx = session.beginTransaction();
            Oferta oferta = session.get(Oferta.class, id);
            if (oferta != null) {
                session.remove(oferta);
            }
            tx.commit();
        } catch (Exception e) {
            if (tx != null && tx.isActive()) tx.rollback();
            throw e;
        }
    }
}