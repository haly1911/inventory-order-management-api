CREATE TABLE IF NOT EXISTS roles (
	id INT PRIMARY KEY AUTO_INCREMENT,
	`name` VARCHAR(255) NOT NULL UNIQUE
);

CREATE TABLE IF NOT EXISTS users (
	id INT PRIMARY KEY AUTO_INCREMENT,
	email VARCHAR(255) NOT NULL UNIQUE,
	`name` VARCHAR(255) NOT NULL,
	`password` VARCHAR(255) NOT NULL,
	phone VARCHAR(255),
	birthday DATE,
	role_id INT NOT NULL,
	
	`created_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
	`updated_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
	`deleted_by` INT NULL DEFAULT NULL,
	`deleted_at` TIMESTAMP NULL DEFAULT NULL,
	
	FOREIGN KEY (role_id) REFERENCES roles (id),
	CONSTRAINT fk_users_deleted_by FOREIGN KEY (deleted_by) REFERENCES users (id)
);

CREATE TABLE IF NOT EXISTS customers (
	id INT PRIMARY KEY AUTO_INCREMENT,
	`name` VARCHAR(255) NOT NULL,
	address TEXT,
	phone VARCHAR(255) NOT NULL,
	
	`created_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
	`updated_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
	`deleted_by` INT NULL DEFAULT NULL,
	`deleted_at` TIMESTAMP NULL DEFAULT NULL,
	
	FOREIGN KEY (deleted_by) REFERENCES users (id)
);

CREATE TABLE IF NOT EXISTS categories (
	id INT PRIMARY KEY AUTO_INCREMENT,
	`name` VARCHAR(255) NOT NULL UNIQUE,
	
	`created_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
	`updated_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
	`deleted_by` INT NULL DEFAULT NULL,
	`deleted_at` TIMESTAMP NULL DEFAULT NULL,
	
	FOREIGN KEY (deleted_by) REFERENCES users (id)
);

CREATE TABLE IF NOT EXISTS products (
	id INT PRIMARY KEY AUTO_INCREMENT,
	sku VARCHAR(255) NOT NULL UNIQUE,
	`name` VARCHAR(255) NOT NULL,
	category_id INT NOT NULL,
	price DECIMAL(12, 2) UNSIGNED NOT NULL,
	description TEXT,
	
	`created_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
	`updated_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
	`deleted_by` INT NULL DEFAULT NULL,
	`deleted_at` TIMESTAMP NULL DEFAULT NULL,
	
	FOREIGN KEY (category_id) REFERENCES categories (id),
	FOREIGN KEY (deleted_by) REFERENCES users (id)
);

CREATE TABLE IF NOT EXISTS warehouses (
	id INT PRIMARY KEY AUTO_INCREMENT,
	`name` VARCHAR(255) NOT NULL,
	address TEXT,
	
	`created_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
	`updated_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
	`deleted_by` INT NULL DEFAULT NULL,
	`deleted_at` TIMESTAMP NULL DEFAULT NULL,
	
	FOREIGN KEY (deleted_by) REFERENCES users (id)
);

CREATE TABLE IF NOT EXISTS inventories (
	product_id INT NOT NULL,
	warehouse_id INT NOT NULL,
	quantity_on_hand INT UNSIGNED NOT NULL DEFAULT 0,
	quantity_reserved INT UNSIGNED NOT NULL DEFAULT 0,
	
	`created_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
	`updated_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
	
	PRIMARY KEY (product_id, warehouse_id),
	FOREIGN KEY (product_id) REFERENCES products (id),
	FOREIGN KEY (warehouse_id) REFERENCES warehouses (id),
	
	CONSTRAINT chk_reserved_quantity CHECK (quantity_reserved <= quantity_on_hand)
);

CREATE TABLE IF NOT EXISTS stock_movements (
	id INT PRIMARY KEY AUTO_INCREMENT,
	product_id INT NOT NULL,
	warehouse_id INT NOT NULL,
	quantity INT NOT NULL,
	movement_type ENUM('In', 'Out', 'Adjustment') NOT NULL,
	user_id INT NOT NULL,
	note VARCHAR(255),
	
	`created_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
	
	FOREIGN KEY (product_id) REFERENCES products (id),
	FOREIGN KEY (warehouse_id) REFERENCES warehouses (id),
	FOREIGN KEY (user_id) REFERENCES users (id)
);

CREATE TABLE IF NOT EXISTS orders (
	id INT PRIMARY KEY AUTO_INCREMENT,
	warehouse_id INT NOT NULL,
	status ENUM('Pending', 'InProgress', 'Cancelled', 'Completed') NOT NULL DEFAULT 'Pending',
	customer_id INT NOT NULL,
	user_id INT NOT NULL,
	
	`created_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
	`updated_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
	
	FOREIGN KEY (warehouse_id) REFERENCES warehouses (id),
	FOREIGN KEY (customer_id) REFERENCES customers (id),
	FOREIGN KEY (user_id) REFERENCES users (id)
);

CREATE TABLE IF NOT EXISTS order_items (
	id INT PRIMARY KEY AUTO_INCREMENT,
	order_id INT NOT NULL,
	product_id INT NOT NULL,
	quantity INT UNSIGNED NOT NULL,
	snapshot_price DECIMAL(12, 2) UNSIGNED NOT NULL,
	
	`created_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
	`updated_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
	
	UNIQUE (order_id, product_id),
	
	FOREIGN KEY (order_id) REFERENCES orders (id),
	FOREIGN KEY (product_id) REFERENCES products (id),
	
	CONSTRAINT chk_order_item_quantity CHECK (quantity > 0)
);

CREATE TABLE IF NOT EXISTS stock_transfers (
	id INT PRIMARY KEY AUTO_INCREMENT,
	from_warehouse_id INT NOT NULL,
	to_warehouse_id INT NOT NULL,
	status ENUM('Pending', 'InTransit', 'Received') NOT NULL DEFAULT 'Pending',
	user_id INT NOT NULL,
	
	`created_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
	`updated_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
	
	FOREIGN KEY (from_warehouse_id) REFERENCES warehouses (id),
	FOREIGN KEY (to_warehouse_id) REFERENCES warehouses (id),
	FOREIGN KEY (user_id) REFERENCES users (id),
	
	CONSTRAINT chk_diff_warehouse CHECK (from_warehouse_id <> to_warehouse_id)
);

CREATE TABLE IF NOT EXISTS stock_transfer_items (
	id INT PRIMARY KEY AUTO_INCREMENT,
	stock_transfer_id INT NOT NULL,
	product_id INT NOT NULL,
	quantity INT UNSIGNED NOT NULL,
	
	UNIQUE (stock_transfer_id, product_id),
	
	`created_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
	`updated_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
	
	FOREIGN KEY (stock_transfer_id) REFERENCES stock_transfers (id),
	FOREIGN KEY (product_id) REFERENCES products (id),
	
	CONSTRAINT chk_stock_transfer_quantity CHECK (quantity > 0)
);

INSERT INTO roles (id, name) VALUES
(1, 'SuperAdmin'),
(2, 'Admin'),
(3, 'WarehouseStaff'),
(4, 'SalesStaff');

INSERT INTO users (id, email, name, password, phone, birthday, role_id) VALUES
(1, 'superadmin@example.com', 'Super Admin', '$2a$10$N9qo8uLOickgx2ZMRZoMyeIjZAgcfl7p92ldGxad68LJZdL17lhWy', '0901111111', '1990-01-01', 1),
(2, 'admin@example.com', 'System Admin', '$2a$10$N9qo8uLOickgx2ZMRZoMyeIjZAgcfl7p92ldGxad68LJZdL17lhWy', '0902222222', '1992-02-02', 2),
(3, 'warehouse@example.com', 'Warehouse Staff', '$2a$10$N9qo8uLOickgx2ZMRZoMyeIjZAgcfl7p92ldGxad68LJZdL17lhWy', '0903333333', '1995-03-03', 3),
(4, 'sales@example.com', 'Sales Staff', '$2a$10$N9qo8uLOickgx2ZMRZoMyeIjZAgcfl7p92ldGxad68LJZdL17lhWy', '0904444444', '1997-04-04', 4);

INSERT INTO customers (id, name, address, phone) VALUES
(1, 'Nguyen Van An', 'District 1, Ho Chi Minh City', '0911111111'),
(2, 'Tran Thi Binh', 'District 3, Ho Chi Minh City', '0922222222'),
(3, 'Le Van Cuong', 'Thu Duc City, Ho Chi Minh City', '0933333333');

INSERT INTO categories (id, name) VALUES
(1, 'Electronics'),
(2, 'Home Appliances'),
(3, 'Accessories');

INSERT INTO products (id, sku, name, category_id, price, description) VALUES
(1, 'ELEC-001', 'Wireless Mouse', 1, 250000.00, 'Wireless computer mouse'),
(2, 'ELEC-002', 'Mechanical Keyboard', 1, 850000.00, 'Mechanical keyboard'),
(3, 'HOME-001', 'Electric Kettle', 2, 450000.00, 'Electric water kettle');

INSERT INTO warehouses (id, name, address) VALUES
(1, 'Ho Chi Minh Warehouse', 'District 12, Ho Chi Minh City'),
(2, 'Binh Duong Warehouse', 'Di An, Binh Duong');

INSERT INTO inventories (product_id, warehouse_id, quantity_on_hand, quantity_reserved) VALUES
(1, 1, 100, 5),
(1, 2, 40, 0),
(2, 1, 57, 0),
(2, 2, 25, 0),
(3, 1, 20, 0),
(3, 2, 30, 0);

INSERT INTO stock_movements (product_id, warehouse_id, quantity, movement_type, user_id, note) VALUES
(1, 1, 100, 'In', 3, 'Initial stock'),
(1, 2, 40, 'In', 3, 'Initial stock'),
(2, 1, 60, 'In', 3, 'Initial stock'),
(2, 1, 3, 'Out', 3, 'Order fulfillment'),
(2, 2, 25, 'In', 3, 'Initial stock'),
(3, 1, 30, 'In', 3, 'Initial stock'),
(3, 1, 10, 'Out', 3, 'Stock transfer'),
(3, 2, 20, 'In', 3, 'Initial stock'),
(3, 2, 10, 'In', 3, 'Stock transfer received');

INSERT INTO orders (id, warehouse_id, status, customer_id, user_id) VALUES
(1, 1, 'Pending', 1, 4),
(2, 1, 'Completed', 2, 4);

INSERT INTO order_items (order_id, product_id, quantity, snapshot_price) VALUES
(1, 1, 5, 250000.00),
(2, 2, 3, 850000.00);

INSERT INTO stock_transfers (id, from_warehouse_id, to_warehouse_id, status, user_id) VALUES
(1, 1, 2, 'Received', 3);

INSERT INTO stock_transfer_items (stock_transfer_id, product_id, quantity) VALUES
(1, 3, 10);