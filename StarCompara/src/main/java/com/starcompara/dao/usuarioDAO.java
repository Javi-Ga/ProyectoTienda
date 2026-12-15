package com.starcompara.dao;

import com.starcompara.config.HibernateUtil;
import com.starcompara.model.Usuario;
import org.hibernate.Session;
import org.hibernate.Transaction;
import java.util.List;

public class UsuarioDAO {

    public Usuario buscarPorEmail(String email) {
        try (Session session = HibernateUtil.getSessionFactory().openSession()) {
            return session.createQuery(
                    "SELECT u FROM Usuario u " +
                    "LEFT JOIN FETCH u.tienda " +
                    "WHERE u.email = :email",
                    Usuario.class
            ).setParameter("email", email)
             .uniqueResult();
        }
    }

    public boolean existeEmail(String email) {
        try (Session session = HibernateUtil.getSessionFactory().openSession()) {
            Long total = session.createQuery(
                    "SELECT COUNT(u) FROM Usuario u WHERE u.email = :email",
                    Long.class
            ).setParameter("email", email)
             .uniqueResult();
            return total != null && total > 0;
        }
    }

    public void registrar(Usuario usuario) {
        Transaction tx = null;
        try (Session session = HibernateUtil.getSessionFactory().openSession()) {
            tx = session.beginTransaction();
            session.persist(usuario);
            tx.commit();
        } catch (Exception e) {
            if (tx != null && tx.isActive()) tx.rollback();
            throw e;
        }
    }

public void guardar(Usuario usuario) {
    Transaction tx = null;
    try (Session session = HibernateUtil.getSessionFactory().openSession()) {
        tx = session.beginTransaction();
        session.persist(usuario);
        tx.commit();
    } catch (Exception e) {
        if (tx != null) tx.rollback();
        throw e;
    }
}

public List<Usuario> listarTodos() {
    try (Session session = HibernateUtil.getSessionFactory().openSession()) {
        return session.createQuery("FROM Usuario ORDER BY id DESC", Usuario.class).list();
    }
}

}
