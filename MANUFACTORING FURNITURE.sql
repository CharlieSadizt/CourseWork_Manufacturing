-- CREATE DATABASE manufactoring

-- люди
CREATE TABLE people (
    id SERIAL PRIMARY KEY,
    first_name VARCHAR(100) NOT NULL,
    last_name VARCHAR(100) NOT NULL,
    patronymic VARCHAR(100),
    phone VARCHAR(20) UNIQUE
);

-- раб места
CREATE TABLE vacancy (
    id SERIAL PRIMARY KEY,
    name VARCHAR(200) NOT NULL,
	salary DECIMAL(10,2) CHECK (salary > 0)
);

-- поставщики
CREATE TABLE suppliers (
    id SERIAL PRIMARY KEY,
    person_id INTEGER,
    rating INTEGER CHECK (rating >= 0 AND rating <= 10),
	FOREIGN KEY (person_id) REFERENCES people(id)
);

-- материалы
CREATE TABLE materials (
    id SERIAL PRIMARY KEY,
    supplier_id INTEGER,
    name VARCHAR(200) NOT NULL,
    unit_price DECIMAL(10,2) CHECK (unit_price >= 0),
	FOREIGN KEY (supplier_id) REFERENCES suppliers(id)
);

-- работники
CREATE TABLE employees (
    id SERIAL PRIMARY KEY,
    vacancy_id INTEGER,
    hire_date DATE DEFAULT CURRENT_DATE,
    person_id INTEGER,
	FOREIGN KEY (vacancy_id) REFERENCES vacancy(id),
	FOREIGN KEY (person_id) REFERENCES people(id)
);

-- изделия
CREATE TABLE products (
    id SERIAL PRIMARY KEY,
    name VARCHAR(50) NOT NULL,
    length DECIMAL(10,2) CHECK (length > 0),
    width DECIMAL(10,2) CHECK (width > 0),
    employee_id INTEGER,
	FOREIGN KEY (employee_id) REFERENCES employees(id)
);

-- заказчики
CREATE TABLE customers (
    id SERIAL PRIMARY KEY,
    person_id INTEGER,
    address TEXT NOT NULL,
	FOREIGN KEY (person_id) REFERENCES people(id)
);

-- позиции
CREATE TABLE order_items (
    id SERIAL PRIMARY KEY,
    product_id INTEGER,
    unit_price DECIMAL(10,2) CHECK (unit_price >= 0),
	FOREIGN KEY (product_id) REFERENCES products(id)
);

-- заказы
CREATE TABLE orders (
    id SERIAL PRIMARY KEY,
    order_item_id INTEGER,
    quantity INTEGER NOT NULL CHECK (quantity > 0),
    status VARCHAR(15) DEFAULT 'ОБРАБОТКА' CHECK (status IN ('ОБРАБОТКА', 'ПРОИЗВОДИТСЯ', 'ВЫПОЛНЕН', 'ОТМЕНЕН')),
    order_date DATE NOT NULL DEFAULT CURRENT_DATE,
    customer_id INTEGER,
	FOREIGN KEY (order_item_id) REFERENCES order_items(id),
	FOREIGN KEY (customer_id) REFERENCES customers(id)
);

-- техпроцесс
CREATE TABLE techprocess (
    id SERIAL PRIMARY KEY,
    product_id INTEGER,
    material_id INTEGER,
    material_quantity DECIMAL(10,2) NOT NULL CHECK (material_quantity > 0),
	FOREIGN KEY (product_id) REFERENCES products(id),
	FOREIGN KEY (material_id) REFERENCES materials(id)
);

-- индексы по вн ключам
CREATE INDEX idx_materials_supplier ON materials(supplier_id);

CREATE INDEX idx_suppliers_person ON suppliers(person_id);

CREATE INDEX idx_employees_vacancy ON employees(vacancy_id);
CREATE INDEX idx_employees_person ON employees(person_id);

CREATE INDEX idx_products_employee ON products(employee_id);

CREATE INDEX idx_customers_person ON customers(person_id);

CREATE INDEX idx_order_items_product ON order_items(product_id);

CREATE INDEX idx_orders_customer ON orders(customer_id);
CREATE INDEX idx_orders_order_item ON orders(order_item_id);

CREATE INDEX idx_techprocess_product ON techprocess(product_id);
CREATE INDEX idx_techprocess_material ON techprocess(material_id);


-- люди
CREATE VIEW view_people_basic AS
SELECT id, TRIM(CONCAT_WS(' ', people.first_name, people.last_name)) AS full_name, phone
FROM people;

-- работники с именем
CREATE VIEW employee_with_person AS
SELECT e.id, TRIM(CONCAT_WS(' ', p.first_name, p.last_name)) AS full_name, e.hire_date, e.vacancy_id
FROM employees e
JOIN people p ON e.person_id = p.id;

-- материалы с поставщиками
CREATE VIEW material_with_supplier AS
SELECT m.id, m.name AS material_name, m.unit_price, s.rating AS supplier_rating
FROM materials m
JOIN suppliers s ON m.supplier_id = s.id;

-- заказы с адресом
CREATE VIEW order_with_customer AS
SELECT o.id, o.status, o.order_date, c.address
FROM orders o
JOIN customers c ON o.customer_id = c.id;

-- поставщики с лучшими рейтингами (ср рейтинг выше 5)
CREATE VIEW high_rating_suppliers AS
SELECT s.id, TRIM(CONCAT_WS(' ', p.first_name, p.last_name)) AS full_name, AVG(s.rating) AS avg_rating, COUNT(*) AS supplier_count
FROM suppliers s
JOIN people p ON s.person_id = p.id
GROUP BY s.id, p.first_name, p.last_name
HAVING AVG(rating) > 5;

-- удаление материала при удалении поставщика
CREATE OR REPLACE FUNCTION cascade_delete_materials() 
RETURNS TRIGGER AS $$
BEGIN
    DELETE FROM materials WHERE supplier_id = OLD.id;
    RETURN OLD;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_cascade_delete_materials
BEFORE DELETE ON suppliers
FOR EACH ROW EXECUTE FUNCTION cascade_delete_materials();


-- удаление связанных всех связанных при удалении человека
CREATE OR REPLACE FUNCTION cascade_delete_people() 
RETURNS TRIGGER AS $$
BEGIN
    DELETE FROM suppliers WHERE person_id = OLD.id;
    DELETE FROM customers WHERE person_id = OLD.id;
    DELETE FROM employees WHERE person_id = OLD.id;
    RETURN OLD;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_cascade_delete_people
BEFORE DELETE ON people
FOR EACH ROW EXECUTE FUNCTION cascade_delete_people();


-- удаление заказов при удалении заказчика
CREATE OR REPLACE FUNCTION cascade_delete_orders() RETURNS TRIGGER AS $$
BEGIN
    DELETE FROM orders WHERE customer_id = OLD.id;
    RETURN OLD;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_cascade_delete_orders
BEFORE DELETE ON customers
FOR EACH ROW EXECUTE FUNCTION cascade_delete_orders();