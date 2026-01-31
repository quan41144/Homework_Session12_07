create database Homework_session12_07;
-- create table
create table products(
	product_id serial primary key,
	name varchar(50) not null,
	price numeric(10,2) not null,
	stock int not null
);
create table orders(
	order_id serial primary key,
	product_id int references products(product_id),
	quantity int not null,
	total_amount numeric(10,2)
);
create table order_log(
	log_id serial primary key,
	order_id int,
	action_time timestamp
);
-- Viết transaction thực hiện
create or replace procedure insert_orders(
	p_product_id int,
	p_quantity int
)
language plpgsql
as $$
declare
	v_stock int;
	v_order_id int;
	v_price numeric;
begin
	select stock, price into v_stock, v_price from products where product_id = p_product_id;
	if v_stock >= p_quantity then
	-- Thêm đơn hàng vào orders
		insert into orders(product_id, quantity, total_amount) values
		(p_product_id, p_quantity, v_price * p_quantity);
		select order_id into v_order_id from orders where product_id = p_product_id;
	-- Ghi log vào order_log
		insert into order_log(order_id, action_time) values
		(v_order_id, now());
	-- Giảm stock trong products
		update products set stock = stock - p_quantity where product_id = p_product_id;
	else
		raise exception 'Số lượng tồn kho không đủ!';
	end if;
exception
	when others then
		raise notice 'Đã xảy ra lỗi!';
		raise;
end;
$$;
insert into products (name, price, stock) values
('Gaming Mouse RGB', 45.00, 120),
('Mechanical Keyboard Blue Switch', 75.50, 80),
('Monitor 27 inch 144Hz', 299.99, 25),
('USB-C to HDMI Adapter', 15.00, 200),
('Wireless Headphones', 89.00, 50),
('High-speed Webcam 4K', 110.00, 35),
('Ergonomic Office Chair', 210.00, 15),
('External SSD 1TB', 135.00, 60),
('Bluetooth Desktop Speakers', 55.25, 40),
('Laptop Cooling Pad', 25.00, 100);
-- Thực hành thử: nhập đơn hàng với số lượng vượt quá tồn kho → transaction rollback.
call insert_orders(1, 10);
call insert_orders(2, 100);
select * from orders;
select * from order_log;