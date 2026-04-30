-- 1. Creación de la base de datos
CREATE DATABASE IF NOT EXISTS tienda_virtual;
USE tienda_virtual;

-- 2. Tabla Category
CREATE TABLE category (
    id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    registered_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    is_active BOOLEAN DEFAULT TRUE
)ENGINE=InnoDB;

-- 3. Tabla Product
CREATE TABLE product (
    id INT AUTO_INCREMENT PRIMARY KEY,
    category_id INT NOT NULL,
    name VARCHAR(100) NOT NULL,
    price DECIMAL(10, 2) NOT NULL,
    stock INT NOT NULL,
    registered_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    is_active BOOLEAN DEFAULT TRUE,
    FOREIGN KEY (category_id) REFERENCES Category(id)
);

-- 4. Tabla User
CREATE TABLE user (
    id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    birth_date DATE NOT NULL,
    age INT AS (TIMESTAMPDIFF(YEAR, birth_date, CURDATE())),
    gender VARCHAR(20),
    registered_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    is_active BOOLEAN DEFAULT TRUE
)ENGINE=InnoDB;

-- 5. Tabla Sales
CREATE TABLE sales (
    id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL,
    date DATE NOT NULL,
    total_sale DECIMAL(10, 2) DEFAULT 0.00,
    registered_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    is_active BOOLEAN DEFAULT TRUE,
    FOREIGN KEY (user_id) REFERENCES User(id)
)ENGINE=InnoDB;

-- 6. Tabla Auxiliar (Many-to-Many entre Sales y Product)
CREATE TABLE sales_item (
    id INT AUTO_INCREMENT PRIMARY KEY,
    sale_id INT NOT NULL,
    product_id INT NOT NULL,
    quantity INT NOT NULL,
    price DECIMAL(10, 2) NOT NULL, -- Precio al momento de la venta
    FOREIGN KEY (sale_id) REFERENCES Sales(id),
    FOREIGN KEY (product_id) REFERENCES Product(id)
);

-- 7. Trigger para calcular el total_sale automáticamente
DELIMITER //
CREATE TRIGGER update_total_sale_after_insert 
AFTER INSERT ON Sales_Items
FOR EACH ROW
BEGIN
    UPDATE Sales 
    SET total_sale = (SELECT SUM(quantity * price) FROM Sales_Items WHERE sale_id = NEW.sale_id)
    WHERE id = NEW.sale_id;
END;
//
DELIMITER ;

-- 8. INSERTS (Datos de prueba)

-- Categorías
INSERT INTO Category (name) VALUES ('Electrónica'), ('Hogar'), ('Ropa');

-- Productos
INSERT INTO Product (category_id, name, price, stock) VALUES 
(1, 'Laptop', 1200.00, 10),
(1, 'Mouse', 25.00, 50),
(2, 'Lámpara', 45.00, 20);

-- Usuarios
INSERT INTO User (name, birth_date, gender) VALUES 
('Ana García', '1995-05-15', 'Femenino'),
('Carlos Pérez', '1988-10-22', 'Masculino'),
('Lucía Díaz', '2000-01-10', 'Femenino');

-- Ventas
INSERT INTO Sales (user_id, date) VALUES 
(1, '2026-04-01'),
(2, '2026-04-02'),
(3, '2026-04-03');

-- Sales_Items (Esto disparará el cálculo del total_sale en la tabla Sales)
INSERT INTO sales_item (sale_id, product_id, quantity, price) VALUES 
(1, 1, 1, 1200.00), -- Venta 1: 1 Laptop
(1, 2, 2, 25.00),   -- Venta 1: 2 Mouses
(2, 3, 1, 45.00);   -- Venta 2: 1 Lámpara


