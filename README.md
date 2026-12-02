# StarCompara

**Comparador de precios con compra transaccional** — Proyecto Web en Java con Hibernate/JPA.

StarCompara es una aplicación web planteada como un *marketplace* con comparador de ofertas para la venta de componentes electrónicos. Varias tiendas ficticias (5 tiendas con entre 20 y 30 productos cada una) ofrecen el mismo producto a distinto precio; la aplicación compara las ofertas, destaca el mejor precio y permite realizar una compra simulada con descuento de stock atómico en base de datos.

---

## Características principales

- **Gestión de usuarios y seguridad (RF-01):** Registro con validación para dos roles (`CLIENTE` y `ADMIN` de tienda), inicio/cierre de sesión con `HttpSession`, historial de compras y lista de favoritos para seguir precios.
- **Catálogo y búsqueda (RF-02):** Navegación abierta con búsqueda por nombre, filtros por categoría y rango de precio, mostrando el precio mínimo (*"Desde X €"*) entre todas las tiendas.
- **Comparador de ofertas (RF-03):** Ficha de producto con tabla comparativa ordenada por precio, stock disponible, resaltado de la oferta más barata y cálculo del ahorro.
- **Carrito y compra transaccional (RF-04):** Gestión de cantidades y eliminación de artículos. Al confirmar el pedido se ejecuta una transacción atómica en Hibernate que registra el pedido y descuenta el stock evitando ventas sin disponibilidad.
- **Panel Admin-Tienda CRUD (RF-05):** Gestión de productos, precios y stock restringida a cada tienda. Rutas `/admin/*` protegidas mediante filtro de comprobación de rol en sesión.
- **Consentimiento de cookies RGPD (RF-06):** Banner flotante en la primera visita (*Rechazar*, *Solo necesarias*, *Aceptar todas*) guardado en cookie `HttpOnly` y `Secure`.
- **Modo oscuro / claro (RF-07):** Interruptor de tema en la interfaz con persistencia en cookie o sesión.

---

## Stack tecnológico

| Capa | Tecnología |
| :--- | :--- |
| **Lenguaje** | Java 17+ |
| **Arquitectura** | MVC estándar (Jakarta Servlets & JSP) |
| **Construcción y dependencias** | Apache Maven (empaquetado `.war`) |
| **Servidor de aplicaciones** | Apache Tomcat 10+ |
| **ORM / Persistencia** | Hibernate / JPA |
| **Base de datos** | MySQL 8+ / MariaDB (`starcomparadb`) |
| **Seguridad** | jBCrypt (hash de contraseñas) + Filtros de sesión |
| **Frontend** | HTML5, CSS3, JavaScript |

---

## Modelo de datos y decisiones de diseño

El esquema relacional `starcomparadb` se compone de **8 tablas** mapeadas como entidades `@Entity` en Hibernate/JPA:

- `usuarios`: Credenciales con contraseña cifrada en BCrypt, rol (`CLIENTE` / `ADMIN`) y relación opcional con `tiendas` para cuentas Admin-Tienda.
- `categorias` y `productos`: Relación `1:N` (`@OneToMany` / `@ManyToOne`).
- `tiendas`: Vendedores ficticios con valoración y logotipo.
- `ofertas`: Entidad central que une `producto` y `tienda` con `precio` y `stock`, con restricción `UNIQUE (producto_id, tienda_id)`.
- `pedidos` y `lineas_pedido`: Registro de compras; cada línea guarda `precio_unitario` para preservar el histórico aunque cambie el precio de la oferta.
- `favoritos`: Tabla intermedia (`@ManyToMany`) entre `usuarios` y `productos`.

### Detalles técnicos clave
- **Control de concurrencia:** Atributo `version` anotado con `@Version` en `Oferta` para evitar condiciones de carrera sobre el último stock disponible.
- **Integridad transaccional:** Verificación de stock, descuento y creación de pedido/líneas dentro de una única transacción de Hibernate con *rollback* automático ante fallos.
- **Rendimiento:** Índice `idx_oferta_precio` para optimizar la consulta del comparador (`FROM Oferta o WHERE o.producto.id = :id ORDER BY o.precio ASC`).
- **Esquema:** `script.sql` actúa como fuente de verdad con datos de prueba (*seed data*) y `hbm2ddl.auto` configurado en `validate` o `none`.

---

## Flujo de pantallas (Wireframes)

El diseño de la interfaz (realizado en Figma) cubre 6 pantallas principales:

1. **Banner de cookies:** Consentimiento inicial RGPD.
2. **Inicio:** Buscador principal, menú de categorías y selección del día.
3. **Resultados de búsqueda:** Listado con filtros (precio, marca, características) y ordenación.
4. **Producto en detalle:** Comparativa de ofertas, ahorro, stock y botón de añadir al carrito.
5. **Datos y pago:** Formulario de entrega, método de pago (Tarjeta, PayPal o Bizum) y resumen del pedido.
6. **Confirmación:** Número de pedido, fecha estimada de entrega y resumen final.

---

## Planificación del proyecto

El desarrollo está planificado en **4 hitos** con un esfuerzo total estimado de **30 horas** (10 horas por miembro):

| Hito | Descripción | Horas |
| :--- | :--- | :---: |
| **Hito 1 · Análisis y Diseño** | Requisitos (RF/RNF), modelo E-R, diagrama de clases, mockups y Gantt. | 6 h |
| **Hito 2 · Configuración y BBDD** | Entorno Maven, script SQL (*seed data*), Hibernate y mapeo `@Entity`. | 4 h |
| **Hito 3 · Lógica y seguridad** | Patrón DAO, Servlets MVC, registro/login con BCrypt y panel Admin-Tienda. | 10 h |
| **Hito 4 · Interfaz, extras y cierre** | Vistas JSP, carrito, transacciones de stock, cookies RGPD, modo oscuro, pruebas y defensa. | 10 h |

---

## Equipo

- **Moisés Omoregbe** — Coordinador del equipo
- **Andrea Flores** — Desarrolladora
- **Javier Gamarra** — Desarrollador

**Repositorio:** `github.com/Javi-Ga/Proyecto_Tienda`
