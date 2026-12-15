-- =============================================================================
-- StarCompara - Esquema original + Datos de prueba (seed data)
-- Contraseña de ejemplo para los usuarios (hash BCrypt): 123456 (reemplazar por hash real de jBCrypt)
-- =============================================================================
DROP DATABASE IF EXISTS starcomparadb;
CREATE DATABASE starcomparadb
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

-- =============================================================================
-- INSERCIÓN DE DATOS FICTICIOS (SEED DATA)
-- Orden respetando claves foráneas: tiendas -> usuarios -> categorias -> productos -> ofertas -> pedidos -> lineas_pedido -> favoritos
-- =============================================================================

-- 1. Tiendas (5 tiendas ficticias, valoracion entre 0.0 y 5.0)
INSERT INTO tiendas (id, nombre, logo_url, valoracion) VALUES
(1, 'Voltix Components', '/img/tiendas/voltix.png', 4.7),
(2, 'ByteBazar', '/img/tiendas/bytebazar.png', 4.5),
(3, 'ChipNorte', '/img/tiendas/chipnorte.png', 4.8),
(4, 'MegaCircuito', '/img/tiendas/megacircuito.png', 4.3),
(5, 'KiloWatt Tech', '/img/tiendas/kilowatt.png', 4.6);

-- 2. Usuarios (5 Admin-Tienda + 5 Clientes)
INSERT INTO usuarios (id, nombre, email, password, rol, tienda_id) VALUES
(1, 'Admin Voltix', 'admin@voltix.es', '$2a$10$7EqJtq98hPqEX7fNZaFWoOhi5E2p8aC/8m1N8rE9vG7k4iF9W1m2K', 'ADMIN', 1),
(2, 'Admin ByteBazar', 'admin@bytebazar.es', '$2a$10$7EqJtq98hPqEX7fNZaFWoOhi5E2p8aC/8m1N8rE9vG7k4iF9W1m2K', 'ADMIN', 2),
(3, 'Admin ChipNorte', 'admin@chipnorte.es', '$2a$10$7EqJtq98hPqEX7fNZaFWoOhi5E2p8aC/8m1N8rE9vG7k4iF9W1m2K', 'ADMIN', 3),
(4, 'Admin MegaCircuito', 'admin@megacircuito.es', '$2a$10$7EqJtq98hPqEX7fNZaFWoOhi5E2p8aC/8m1N8rE9vG7k4iF9W1m2K', 'ADMIN', 4),
(5, 'Admin KiloWatt', 'admin@kilowatt.es', '$2a$10$7EqJtq98hPqEX7fNZaFWoOhi5E2p8aC/8m1N8rE9vG7k4iF9W1m2K', 'ADMIN', 5),
(6, 'Clara García López', 'clara@email.com', '$2a$10$7EqJtq98hPqEX7fNZaFWoOhi5E2p8aC/8m1N8rE9vG7k4iF9W1m2K', 'CLIENTE', NULL),
(7, 'Moisés Omoregbe', 'moises@starcompara.es', '$2a$10$7EqJtq98hPqEX7fNZaFWoOhi5E2p8aC/8m1N8rE9vG7k4iF9W1m2K', 'CLIENTE', NULL),
(8, 'Andrea Flores', 'andrea@starcompara.es', '$2a$10$7EqJtq98hPqEX7fNZaFWoOhi5E2p8aC/8m1N8rE9vG7k4iF9W1m2K', 'CLIENTE', NULL),
(9, 'Javier Gamarra', 'javier@starcompara.es', '$2a$10$7EqJtq98hPqEX7fNZaFWoOhi5E2p8aC/8m1N8rE9vG7k4iF9W1m2K', 'CLIENTE', NULL),
(10, 'Lucas Martín', 'lucas.martin@email.com', '$2a$10$7EqJtq98hPqEX7fNZaFWoOhi5E2p8aC/8m1N8rE9vG7k4iF9W1m2K', 'CLIENTE', NULL);

-- 3. Categorías
INSERT INTO categorias (id, nombre, descripcion) VALUES
(1, 'Procesadores', 'CPUs de escritorio y estaciones de trabajo de alto rendimiento'),
(2, 'Tarjetas Gráficas', 'GPUs dedicadas para gaming, renderizado e inteligencia artificial'),
(3, 'Placas Base', 'Placas base ATX y micro-ATX con soporte DDR5 y PCIe 5.0'),
(4, 'Memoria RAM', 'Módulos de memoria DDR4 y DDR5 de alta frecuencia'),
(5, 'Almacenamiento SSD', 'Unidades NVMe M.2 y SSD SATA de alta velocidad'),
(6, 'Audio y Periféricos', 'Auriculares, teclados mecánicos, ratones y monitores');

-- 4. Productos (30 productos; columnas en el mismo orden que tu CREATE TABLE)
INSERT INTO productos (id, nombre, descripcion, categoria_id, imagen_url, datasheet_url) VALUES
(1, 'AMD Ryzen 7 7800X3D', 'Procesador de 8 núcleos y 16 hilos con tecnología 3D V-Cache, hasta 5.0 GHz.', 1, '/img/productos/ryzen7-7800x3d.jpg', '/docs/datasheets/ryzen7-7800x3d.pdf'),
(2, 'Intel Core i5-14600K', '14 núcleos (6P+8E), frecuencia turbo de 5.3 GHz, socket LGA1700.', 1, '/img/productos/i5-14600k.jpg', '/docs/datasheets/i5-14600k.pdf'),
(3, 'AMD Ryzen 5 7600X', '6 núcleos y 12 hilos arquitectura Zen 4, ideal para gaming en 1440p.', 1, '/img/productos/ryzen5-7600x.jpg', '/docs/datasheets/ryzen5-7600x.pdf'),
(4, 'Intel Core i7-14700K', '20 núcleos y 28 hilos con frecuencias hasta 5.6 GHz para creación y juego.', 1, '/img/productos/i7-14700k.jpg', '/docs/datasheets/i7-14700k.pdf'),
(5, 'AMD Ryzen 9 7950X', '16 núcleos y 32 hilos orientados a estaciones de trabajo y renderizado.', 1, '/img/productos/ryzen9-7950x.jpg', '/docs/datasheets/ryzen9-7950x.pdf'),
(6, 'NVIDIA GeForce RTX 4070 Super 12GB', 'GPU arquitectura Ada Lovelace con DLSS 3.5 y Ray Tracing avanzado.', 2, '/img/productos/rtx-4070-super.jpg', '/docs/datasheets/rtx-4070-super.pdf'),
(7, 'AMD Radeon RX 7800 XT 16GB', '16GB GDDR6, excelente rendimiento en 1440p con FSR 3.', 2, '/img/productos/rx-7800-xt.jpg', '/docs/datasheets/rx-7800-xt.pdf'),
(8, 'NVIDIA GeForce RTX 4060 Ti 8GB', 'Tarjeta gráfica eficiente para gaming en 1080p y 1440p.', 2, '/img/productos/rtx-4060-ti.jpg', '/docs/datasheets/rtx-4060-ti.pdf'),
(9, 'AMD Radeon RX 7900 XTX 24GB', 'Tope de gama con 24GB de VRAM para 4K nativo y cargas pesadas.', 2, '/img/productos/rx-7900-xtx.jpg', '/docs/datasheets/rx-7900-xtx.pdf'),
(10, 'NVIDIA GeForce RTX 4080 Super 16GB', 'Potencia extrema en 4K, 16GB GDDR6X y soporte AV1 dual.', 2, '/img/productos/rtx-4080-super.jpg', '/docs/datasheets/rtx-4080-super.pdf'),
(11, 'ASUS TUF Gaming B650-PLUS WiFi', 'Placa base ATX socket AM5, DDR5, PCIe 5.0 M.2 y Wi-Fi 6.', 3, '/img/productos/asus-b650-tuf.jpg', '/docs/datasheets/asus-b650-tuf.pdf'),
(12, 'MSI MAG Z790 Tomahawk WiFi', 'Socket LGA1700, VRM de 16+1+1 fases, LAN 2.5G y Wi-Fi 6E.', 3, '/img/productos/msi-z790-tomahawk.jpg', '/docs/datasheets/msi-z790-tomahawk.pdf'),
(13, 'Gigabyte B760M DS3H AX', 'Formato micro-ATX compacto con soporte DDR5 y conectividad inalámbrica.', 3, '/img/productos/gigabyte-b760m.jpg', '/docs/datasheets/gigabyte-b760m.pdf'),
(14, 'ASRock X670E Steel Legend', 'Chipset X670E con ranura PCIe 5.0 x16 y cuatro ranuras M.2.', 3, '/img/productos/asrock-x670e.jpg', '/docs/datasheets/asrock-x670e.pdf'),
(15, 'MSI PRO B650M-A WiFi', 'Equilibrio entre precio y prestaciones para plataformas AM5.', 3, '/img/productos/msi-b650m-a.jpg', '/docs/datasheets/msi-b650m-a.pdf'),
(16, 'Corsair Vengeance DDR5 32GB (2x16GB) 6000MHz', 'Kit DDR5 CL30 optimizado para perfiles AMD EXPO e Intel XMP.', 4, '/img/productos/corsair-ddr5-32gb.jpg', '/docs/datasheets/corsair-ddr5-32gb.pdf'),
(17, 'G.Skill Trident Z5 RGB 32GB (2x16GB) 6400MHz', 'Disipador de aluminio con iluminación RGB y baja latencia.', 4, '/img/productos/gskill-z5-32gb.jpg', '/docs/datasheets/gskill-z5-32gb.pdf'),
(18, 'Kingston FURY Beast DDR4 32GB (2x16GB) 3200MHz', 'Actualización fiable y de perfil bajo para equipos DDR4.', 4, '/img/productos/kingston-ddr4-32gb.jpg', '/docs/datasheets/kingston-ddr4-32gb.pdf'),
(19, 'Crucial Pro DDR5 64GB (2x32GB) 5600MHz', 'Alta capacidad pensada para edición de vídeo y máquinas virtuales.', 4, '/img/productos/crucial-ddr5-64gb.jpg', '/docs/datasheets/crucial-ddr5-64gb.pdf'),
(20, 'TeamGroup T-Force Delta RGB 32GB 6000MHz', 'Memoria DDR5 con barra de luz panorámica de 120 grados.', 4, '/img/productos/tforce-ddr5-32gb.jpg', '/docs/datasheets/tforce-ddr5-32gb.pdf'),
(21, 'Samsung 990 PRO 2TB NVMe M.2', 'Velocidades de lectura de hasta 7450 MB/s con controlador propio.', 5, '/img/productos/samsung-990pro-2tb.jpg', '/docs/datasheets/samsung-990pro-2tb.pdf'),
(22, 'WD Black SN850X 1TB NVMe M.2', 'SSD PCIe Gen4 optimizado para tiempos de carga mínimos en juegos.', 5, '/img/productos/wd-sn850x-1tb.jpg', '/docs/datasheets/wd-sn850x-1tb.pdf'),
(23, 'Crucial P3 Plus 2TB NVMe M.2', 'Gran capacidad PCIe 4.0 a precio competitivo para uso general.', 5, '/img/productos/crucial-p3plus-2tb.jpg', '/docs/datasheets/crucial-p3plus-2tb.pdf'),
(24, 'Kingston KC3000 1TB NVMe M.2', 'Disipador de grafeno de perfil bajo y 7000 MB/s de lectura.', 5, '/img/productos/kingston-kc3000-1tb.jpg', '/docs/datasheets/kingston-kc3000-1tb.pdf'),
(25, 'Crucial MX500 1TB SATA 2.5', 'SSD SATA clásico con cifrado por hardware y alta durabilidad.', 5, '/img/productos/crucial-mx500-1tb.jpg', '/docs/datasheets/crucial-mx500-1tb.pdf'),
(26, 'Aurora Sound Pro X', 'Auriculares inalámbricos con cancelación de ruido adaptativa y hasta 40 h de batería.', 6, '/img/productos/aurora-sound-pro-x.jpg', '/docs/datasheets/aurora-sound-pro-x.pdf'),
(27, 'NovaBeat Studio', 'Auriculares inalámbricos ANC con Bluetooth 5.3 y carga rápida.', 6, '/img/productos/novabeat-studio.jpg', '/docs/datasheets/novabeat-studio.pdf'),
(28, 'WaveOne Air', 'Auriculares ligeros con audio espacial y micrófonos duales.', 6, '/img/productos/waveone-air.jpg', '/docs/datasheets/waveone-air.pdf'),
(29, 'Pulse Quiet 45', 'Auriculares circumaurales con aislamiento acústico de estudio.', 6, '/img/productos/pulse-quiet-45.jpg', '/docs/datasheets/pulse-quiet-45.pdf'),
(30, 'KeyChron K2 Pro Mecánico', 'Teclado mecánico inalámbrico 75% hot-swap con switches táctiles.', 6, '/img/productos/keychron-k2-pro.jpg', '/docs/datasheets/keychron-k2-pro.pdf');

-- 5. Ofertas (125 ofertas: 22 a 28 productos por tienda, precio >= 0, stock >= 0)
INSERT INTO ofertas (id, producto_id, tienda_id, precio, stock, url_oferta, version) VALUES
(1, 1, 1, 362.84, 1, 'https://www.voltix.es/producto/1', 0),
(2, 2, 1, 337.37, 8, 'https://www.voltix.es/producto/2', 0),
(3, 3, 1, 236.74, 7, 'https://www.voltix.es/producto/3', 0),
(4, 4, 1, 471.09, 37, 'https://www.voltix.es/producto/4', 0),
(5, 5, 1, 597.58, 11, 'https://www.voltix.es/producto/5', 0),
(6, 6, 1, 691.28, 38, 'https://www.voltix.es/producto/6', 0),
(7, 7, 1, 505.90, 36, 'https://www.voltix.es/producto/7', 0),
(8, 8, 1, 443.66, 30, 'https://www.voltix.es/producto/8', 0),
(9, 9, 1, 1108.38, 37, 'https://www.voltix.es/producto/9', 0),
(10, 11, 1, 216.15, 15, 'https://www.voltix.es/producto/11', 0),
(11, 12, 1, 278.90, 28, 'https://www.voltix.es/producto/12', 0),
(12, 13, 1, 152.62, 44, 'https://www.voltix.es/producto/13', 0),
(13, 14, 1, 289.62, 36, 'https://www.voltix.es/producto/14', 0),
(14, 15, 1, 168.19, 18, 'https://www.voltix.es/producto/15', 0),
(15, 16, 1, 115.36, 24, 'https://www.voltix.es/producto/16', 0),
(16, 18, 1, 63.80, 38, 'https://www.voltix.es/producto/18', 0),
(17, 19, 1, 183.45, 17, 'https://www.voltix.es/producto/19', 0),
(18, 20, 1, 105.06, 43, 'https://www.voltix.es/producto/20', 0),
(19, 21, 1, 157.67, 7, 'https://www.voltix.es/producto/21', 0),
(20, 24, 1, 98.49, 24, 'https://www.voltix.es/producto/24', 0),
(21, 25, 1, 73.91, 18, 'https://www.voltix.es/producto/25', 0),
(22, 26, 1, 189.99, 20, 'https://www.voltix.es/producto/26', 0),
(23, 27, 1, 169.68, 16, 'https://www.voltix.es/producto/27', 0),
(24, 28, 1, 134.97, 39, 'https://www.voltix.es/producto/28', 0),
(25, 29, 1, 229.24, 18, 'https://www.voltix.es/producto/29', 0),
(26, 30, 1, 119.10, 29, 'https://www.voltix.es/producto/30', 0),
(27, 2, 2, 287.61, 9, 'https://www.bytebazar.es/producto/2', 0),
(28, 3, 2, 233.23, 25, 'https://www.bytebazar.es/producto/3', 0),
(29, 5, 2, 556.24, 32, 'https://www.bytebazar.es/producto/5', 0),
(30, 6, 2, 720.42, 6, 'https://www.bytebazar.es/producto/6', 0),
(31, 7, 2, 565.05, 44, 'https://www.bytebazar.es/producto/7', 0),
(32, 8, 2, 375.72, 28, 'https://www.bytebazar.es/producto/8', 0),
(33, 9, 2, 1057.52, 9, 'https://www.bytebazar.es/producto/9', 0),
(34, 10, 2, 1071.20, 15, 'https://www.bytebazar.es/producto/10', 0),
(35, 11, 2, 206.56, 11, 'https://www.bytebazar.es/producto/11', 0),
(36, 13, 2, 135.72, 20, 'https://www.bytebazar.es/producto/13', 0),
(37, 15, 2, 168.59, 7, 'https://www.bytebazar.es/producto/15', 0),
(38, 16, 2, 121.08, 38, 'https://www.bytebazar.es/producto/16', 0),
(39, 18, 2, 64.97, 44, 'https://www.bytebazar.es/producto/18', 0),
(40, 19, 2, 215.43, 3, 'https://www.bytebazar.es/producto/19', 0),
(41, 20, 2, 129.18, 18, 'https://www.bytebazar.es/producto/20', 0),
(42, 21, 2, 161.66, 34, 'https://www.bytebazar.es/producto/21', 0),
(43, 22, 2, 94.38, 28, 'https://www.bytebazar.es/producto/22', 0),
(44, 23, 2, 128.63, 13, 'https://www.bytebazar.es/producto/23', 0),
(45, 25, 2, 79.27, 27, 'https://www.bytebazar.es/producto/25', 0),
(46, 26, 2, 195.66, 32, 'https://www.bytebazar.es/producto/26', 0),
(47, 27, 2, 149.00, 21, 'https://www.bytebazar.es/producto/27', 0),
(48, 28, 2, 131.65, 38, 'https://www.bytebazar.es/producto/28', 0),
(49, 29, 2, 233.37, 34, 'https://www.bytebazar.es/producto/29', 0),
(50, 30, 2, 103.99, 21, 'https://www.bytebazar.es/producto/30', 0),
(51, 1, 3, 376.51, 6, 'https://www.chipnorte.es/producto/1', 0),
(52, 2, 3, 313.18, 37, 'https://www.chipnorte.es/producto/2', 0),
(53, 3, 3, 204.42, 23, 'https://www.chipnorte.es/producto/3', 0),
(54, 4, 3, 387.02, 40, 'https://www.chipnorte.es/producto/4', 0),
(55, 5, 3, 562.67, 36, 'https://www.chipnorte.es/producto/5', 0),
(56, 6, 3, 619.56, 2, 'https://www.chipnorte.es/producto/6', 0),
(57, 7, 3, 496.00, 14, 'https://www.chipnorte.es/producto/7', 0),
(58, 8, 3, 373.09, 7, 'https://www.chipnorte.es/producto/8', 0),
(59, 9, 3, 1046.11, 18, 'https://www.chipnorte.es/producto/9', 0),
(60, 11, 3, 200.76, 39, 'https://www.chipnorte.es/producto/11', 0),
(61, 12, 3, 252.31, 41, 'https://www.chipnorte.es/producto/12', 0),
(62, 13, 3, 124.45, 8, 'https://www.chipnorte.es/producto/13', 0),
(63, 14, 3, 292.53, 40, 'https://www.chipnorte.es/producto/14', 0),
(64, 15, 3, 172.32, 23, 'https://www.chipnorte.es/producto/15', 0),
(65, 16, 3, 133.95, 16, 'https://www.chipnorte.es/producto/16', 0),
(66, 17, 3, 144.09, 23, 'https://www.chipnorte.es/producto/17', 0),
(67, 18, 3, 67.10, 28, 'https://www.chipnorte.es/producto/18', 0),
(68, 19, 3, 179.32, 44, 'https://www.chipnorte.es/producto/19', 0),
(69, 20, 3, 112.40, 23, 'https://www.chipnorte.es/producto/20', 0),
(70, 21, 3, 190.02, 7, 'https://www.chipnorte.es/producto/21', 0),
(71, 22, 3, 84.83, 42, 'https://www.chipnorte.es/producto/22', 0),
(72, 23, 3, 131.06, 9, 'https://www.chipnorte.es/producto/23', 0),
(73, 24, 3, 82.38, 16, 'https://www.chipnorte.es/producto/24', 0),
(74, 25, 3, 81.47, 11, 'https://www.chipnorte.es/producto/25', 0),
(75, 26, 3, 225.05, 7, 'https://www.chipnorte.es/producto/26', 0),
(76, 27, 3, 177.04, 26, 'https://www.chipnorte.es/producto/27', 0),
(77, 28, 3, 119.95, 21, 'https://www.chipnorte.es/producto/28', 0),
(78, 29, 3, 209.08, 37, 'https://www.chipnorte.es/producto/29', 0),
(79, 1, 4, 418.09, 42, 'https://www.megacircuito.es/producto/1', 0),
(80, 4, 4, 471.63, 44, 'https://www.megacircuito.es/producto/4', 0),
(81, 5, 4, 568.97, 45, 'https://www.megacircuito.es/producto/5', 0),
(82, 8, 4, 438.81, 22, 'https://www.megacircuito.es/producto/8', 0),
(83, 9, 4, 1101.36, 9, 'https://www.megacircuito.es/producto/9', 0),
(84, 10, 4, 1238.09, 11, 'https://www.megacircuito.es/producto/10', 0),
(85, 11, 4, 194.66, 9, 'https://www.megacircuito.es/producto/11', 0),
(86, 12, 4, 280.58, 12, 'https://www.megacircuito.es/producto/12', 0),
(87, 13, 4, 131.31, 41, 'https://www.megacircuito.es/producto/13', 0),
(88, 15, 4, 159.45, 24, 'https://www.megacircuito.es/producto/15', 0),
(89, 16, 4, 114.81, 43, 'https://www.megacircuito.es/producto/16', 0),
(90, 17, 4, 149.53, 35, 'https://www.megacircuito.es/producto/17', 0),
(91, 18, 4, 70.90, 6, 'https://www.megacircuito.es/producto/18', 0),
(92, 21, 4, 158.91, 30, 'https://www.megacircuito.es/producto/21', 0),
(93, 22, 4, 101.43, 5, 'https://www.megacircuito.es/producto/22', 0),
(94, 24, 4, 81.03, 11, 'https://www.megacircuito.es/producto/24', 0),
(95, 25, 4, 83.75, 19, 'https://www.megacircuito.es/producto/25', 0),
(96, 26, 4, 229.99, 13, 'https://www.megacircuito.es/producto/26', 0),
(97, 27, 4, 172.21, 38, 'https://www.megacircuito.es/producto/27', 0),
(98, 28, 4, 139.73, 38, 'https://www.megacircuito.es/producto/28', 0),
(99, 29, 4, 201.95, 7, 'https://www.megacircuito.es/producto/29', 0),
(100, 30, 4, 122.94, 12, 'https://www.megacircuito.es/producto/30', 0),
(101, 1, 5, 404.57, 26, 'https://www.kilowatt.es/producto/1', 0),
(102, 4, 5, 434.98, 12, 'https://www.kilowatt.es/producto/4', 0),
(103, 5, 5, 556.99, 5, 'https://www.kilowatt.es/producto/5', 0),
(104, 6, 5, 641.09, 5, 'https://www.kilowatt.es/producto/6', 0),
(105, 7, 5, 591.30, 16, 'https://www.kilowatt.es/producto/7', 0),
(106, 8, 5, 426.95, 45, 'https://www.kilowatt.es/producto/8', 0),
(107, 9, 5, 922.82, 38, 'https://www.kilowatt.es/producto/9', 0),
(108, 10, 5, 1224.85, 29, 'https://www.kilowatt.es/producto/10', 0),
(109, 11, 5, 225.71, 12, 'https://www.kilowatt.es/producto/11', 0),
(110, 12, 5, 291.03, 18, 'https://www.kilowatt.es/producto/12', 0),
(111, 14, 5, 320.85, 14, 'https://www.kilowatt.es/producto/14', 0),
(112, 15, 5, 183.80, 4, 'https://www.kilowatt.es/producto/15', 0),
(113, 16, 5, 114.18, 24, 'https://www.kilowatt.es/producto/16', 0),
(114, 17, 5, 147.44, 29, 'https://www.kilowatt.es/producto/17', 0),
(115, 18, 5, 75.66, 18, 'https://www.kilowatt.es/producto/18', 0),
(116, 20, 5, 111.57, 9, 'https://www.kilowatt.es/producto/20', 0),
(117, 21, 5, 169.70, 5, 'https://www.kilowatt.es/producto/21', 0),
(118, 23, 5, 127.52, 17, 'https://www.kilowatt.es/producto/23', 0),
(119, 24, 5, 84.82, 32, 'https://www.kilowatt.es/producto/24', 0),
(120, 25, 5, 78.76, 17, 'https://www.kilowatt.es/producto/25', 0),
(121, 26, 5, 193.80, 45, 'https://www.kilowatt.es/producto/26', 0),
(122, 27, 5, 153.04, 24, 'https://www.kilowatt.es/producto/27', 0),
(123, 28, 5, 127.52, 7, 'https://www.kilowatt.es/producto/28', 0),
(124, 29, 5, 209.00, 20, 'https://www.kilowatt.es/producto/29', 0),
(125, 30, 5, 108.70, 35, 'https://www.kilowatt.es/producto/30', 0);

-- 6. Pedidos
INSERT INTO pedidos (id, usuario_id, fecha_pedido, estado, total) VALUES
(1, 6, '2026-06-15 10:25:00', 'COMPLETADO', 189.99),
(2, 7, '2026-06-16 18:40:00', 'COMPLETADO', 478.20),
(3, 8, '2026-06-17 09:12:00', 'PENDIENTE', 239.90),
(4, 9, '2026-06-18 14:05:00', 'CANCELADO', 157.67);

-- 7. Líneas de pedido (cantidad > 0)
INSERT INTO lineas_pedido (id, pedido_id, oferta_id, cantidad, precio_unitario, subtotal) VALUES
(1, 1, 22, 1, 189.99, 189.99),
(2, 2, 1, 1, 362.84, 362.84),
(3, 2, 15, 1, 115.36, 115.36),
(4, 3, 77, 2, 119.95, 239.90),
(5, 4, 19, 1, 157.67, 157.67);

-- 8. Favoritos
INSERT INTO favoritos (usuario_id, producto_id) VALUES
(6, 26),
(6, 27),
(6, 21),
(7, 1),
(7, 6),
(7, 16),
(8, 28),
(8, 29),
(8, 30),
(9, 2),
(9, 7),
(9, 22),
(10, 26),
(10, 11);
