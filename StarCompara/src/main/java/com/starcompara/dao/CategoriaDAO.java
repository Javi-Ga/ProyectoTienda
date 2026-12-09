package com.starcompara.dao;

import com.starcompara.config.HibernateUtil;
import com.starcompara.model.Categoria;
import org.hibernate.Session;

import java.util.List;

public class CategoriaDAO {

    public List<Categoria> listarTodas() {
        try (Session session = HibernateUtil.getSessionFactory().openSession()) {
            return session.createQuery(
                    "FROM Categoria ORDER BY nombre ASC",
                    Categoria.class
            ).list();
        }
    }

    public Categoria buscarPorId(Long id) {
        try (Session session = HibernateUtil.getSessionFactory().openSession()) {
            return session.get(Categoria.class, id);
        }
    }
}