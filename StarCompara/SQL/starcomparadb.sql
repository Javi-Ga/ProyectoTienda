CREATE DATABASE IF NOT EXISTS starcomparadb
    CHARACTER SET utf8mb4
    COLLATE utf8mb4_unicode_ci;

USE starcomparadb;

CREATE TABLE tiendas (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    nombre VARCHAR(100) NOT NULL UNIQUE,
    logo_url VARCHAR(255),
    valoracion DECIMAL(2,1) DEFAULT 5.0,
    CONSTRAINT chk_valoracion CHECK (valoracion BETWEEN 0.0 AND 5.0)
) ENGINE=InnoDB;

CREATE TABLE usuarios (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    nombre VARCHAR(100) NOT NULL,
    email VARCHAR(150) NOT NULL UNIQUE,
    password VARCHAR(255) NOT NULL, -- Almacena el hash cifrado (BCrypt)
    rol ENUM('CLIENTE', 'ADMIN') NOT NULL DEFAULT 'CLIENTE',
    fecha_registro TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    tienda_id BIGINT NULL, -- Solo para cuentas Admin-Tienda
    CONSTRAINT fk_usuarios_tiendas
        FOREIGN KEY (tienda_id) REFERENCES tiendas(id) ON DELETE SET NULL ON UPDATE CASCADE
) ENGINE=InnoDB;

CREATE TABLE categorias (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    nombre VARCHAR(50) NOT NULL UNIQUE,
    descripcion VARCHAR(255)
) ENGINE=InnoDB;

CREATE TABLE productos (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    nombre VARCHAR(150) NOT NULL,
    descripcion TEXT,
    categoria_id BIGINT NOT NULL,
    imagen_url VARCHAR(255),
    datasheet_url VARCHAR(255), -- Enlace a hoja de especificaciones técnicas (opcional)
    fecha_creacion TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_productos_categorias 
        FOREIGN KEY (categoria_id) REFERENCES categorias(id) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB;

CREATE TABLE ofertas (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    producto_id BIGINT NOT NULL,
    tienda_id BIGINT NOT NULL,
    precio DECIMAL(10,2) NOT NULL,
    stock INT NOT NULL DEFAULT 0,
    url_oferta VARCHAR(255),
    version BIGINT NOT NULL DEFAULT 0, -- Control de concurrencia optimista (@Version en Hibernate)
    CONSTRAINT uk_producto_tienda UNIQUE (producto_id, tienda_id), -- Una tienda solo publica 1 oferta por producto
    CONSTRAINT chk_precio_positivo CHECK (precio >= 0.00),
    CONSTRAINT chk_stock_no_negativo CHECK (stock >= 0),
    CONSTRAINT fk_ofertas_productos 
        FOREIGN KEY (producto_id) REFERENCES productos(id) ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT fk_ofertas_tiendas 
        FOREIGN KEY (tienda_id) REFERENCES tiendas(id) ON DELETE CASCADE ON UPDATE CASCADE,
    INDEX idx_oferta_precio (producto_id, precio) -- Acelera la consulta del comparador ordenada por precio
) ENGINE=InnoDB;

CREATE TABLE pedidos (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    usuario_id BIGINT NOT NULL,
    fecha_pedido TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    estado ENUM('PENDIENTE', 'COMPLETADO', 'CANCELADO') NOT NULL DEFAULT 'COMPLETADO',
    total DECIMAL(10,2) NOT NULL,
    CONSTRAINT fk_pedidos_usuarios 
        FOREIGN KEY (usuario_id) REFERENCES usuarios(id) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB;

CREATE TABLE lineas_pedido (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    pedido_id BIGINT NOT NULL,
    oferta_id BIGINT NOT NULL,
    cantidad INT NOT NULL,
    precio_unitario DECIMAL(10,2) NOT NULL, -- Se guarda el precio en el momento de la compra
    subtotal DECIMAL(10,2) NOT NULL,
    CONSTRAINT chk_cantidad_positiva CHECK (cantidad > 0),
    CONSTRAINT fk_lineas_pedidos 
        FOREIGN KEY (pedido_id) REFERENCES pedidos(id) ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT fk_lineas_ofertas 
        FOREIGN KEY (oferta_id) REFERENCES ofertas(id) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB;

CREATE TABLE favoritos (
    usuario_id BIGINT NOT NULL,
    producto_id BIGINT NOT NULL,
    PRIMARY KEY (usuario_id, producto_id),
    CONSTRAINT fk_favoritos_usuarios
        FOREIGN KEY (usuario_id) REFERENCES usuarios(id) ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT fk_favoritos_productos
        FOREIGN KEY (producto_id) REFERENCES productos(id) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB;
