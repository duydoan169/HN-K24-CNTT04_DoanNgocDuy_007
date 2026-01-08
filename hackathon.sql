create database hackathon;
use hackathon;

create table categories (
	category_id varchar(10) primary key,
    category_name varchar(100) unique,
    description text
);

create table products (
	product_id varchar(10) primary key,
    product_name varchar(150) not null,
    price decimal(10,2) not null,
    status varchar(50) not null,
    category_id varchar(10) not null,
    foreign key (category_id) references categories(category_id)
);

create table orders (
	order_id int primary key auto_increment,
    order_date datetime not null,
    total_amount decimal(15,2) not null,
    customer_name varchar(100)
);

create table order_details (
	detail_id int primary key auto_increment,
    order_id int not null,
    product_id varchar(10) not null,
    quantity int not null,
    subtotal decimal(12,2) not null,
    foreign key (order_id) references orders(order_id),
    foreign key (product_id) references products(product_id)
);

insert into categories values 
("C01", "Coffee", "All types of coffee beans and brews"),
("C02", "Tea & Fruit", "Fresh fruit juices and tea"),
("C03", "Bakery", "Cakes and pastries");

insert into products values
("P001", "Espresso", 35000.00, "Available", "C01"),
("P002", "Matcha Latte", 45000.00, "Available", "C02"),
("P003", "Tiramisu", 55000.00, "Available", "C03"),
("P004", "Cold Brew", 50000.00, "Out of Stock", "C01"),
("P005", "Croissant", 30000.00, "Available", "C03");

insert into orders values
(1, '2025-01-01 08:30:00', 80000.00, "Mr. An"),
(2, '2025-01-01 09:15:00', 45000.00, "Ms. Hoa"),
(3, '2025-01-02 14:00:00', 140000.00, "Mr. Binh"),
(4, '2025-01-03 10:00:00', 35000.00, "Anonymous"),
(5, '2025-01-03 11:20:00', 90000.00, "Ms. Lan");

insert into order_details values 
(1, 1, "P001", 1, 35000.00),
(2, 1, "P002", 1, 45000.00),
(3, 3, "P003", 2, 110000.00),
(4, 3, "P005", 1, 30000.00),
(5, 5, "P005", 3, 90000.00);

-- Chuyển trạng thái (status) của sản phẩm 'Cold Brew' sang 'Available'
update products 
set status = "Available"
where product_name = "Cold Brew";

-- Tăng giá bán (price) thêm 10% cho tất cả các sản phẩm thuộc danh mục 'Bakery' (mã 'C03')
update products 
set price = ( price + price * 0.1 )
where category_id = "C03";

-- Xóa các chi tiết đơn hàng (order_details) có số lượng  bằng 0 hoặc nhỏ hơn
delete from order_details
where quantity <= 0;

select product_id, product_name, price
from products
where price >= 40000 and status = "Available";

-- Lấy thông tin order_id, order_date, customer_name của các khách hàng có tên bắt đầu bằng chữ 'M'
select order_id, order_date, customer_name 
from orders 
where customer_name like ('M%');

-- Hiển thị danh sách sản phẩm gồm: product_name, price. Sắp xếp theo giá giảm dần
select product_name, price
from products
order by price desc;

-- Lấy 3 đơn hàng mới nhất (dựa vào order_date)
select * from orders
order by order_date
limit 3;

-- Hiển thị danh sách sản phẩm, bỏ qua 2 sản phẩm đầu tiên và lấy 3 sản phẩm tiếp theo
select * from products
limit 3
offset 2;

-- Hiển thị product_name, price và tên danh mục (category_name) của từng sản phẩm
select p.product_name, p.price, c.category_name
from products p 
join categories c 
on p.category_id = c.category_id;

-- Liệt kê tất cả danh mục và các sản phẩm thuộc danh mục đó. Hiển thị cả những danh mục chưa có sản phẩm nào
select c.category_name, p.product_name
from categories c 
left join products p
on c.category_id = p.category_id;

-- Tính tổng doanh thu của quán theo từng ngày.
select date_format(o.order_date, '%Y-%M-%D'), sum(o.total_amount) as total_per_day
from orders o 
group by date_format(o.order_date, '%Y-%M-%D');

-- Thống kê những đơn hàng (order_id) có từ 2 loại sản phẩm khác nhau trở lên trong order_detail


-- Lấy danh sách sản phẩm có giá cao hơn giá trung bình của tất cả sản phẩm trong quán.
select * from products p
where p.price > (select avg(price) from products);

-- Hiển thị tên các khách hàng đã từng mua sản phẩm 'Matcha Latte'
select o.customer_name from orders o
where o.order_id in (select distinct oi.order_id from order_details oi
join products p on oi.product_id = p.product_id
where p.product_name = 'Matcha Latte');

-- Hiển thị bảng thông tin về đơn hàng gồm: order_id, order_date, product_name, quantity, subtotal
select o.order_id, o.order_date, p.product_name, od.quantity, od.subtotal
from orders o 
join order_details od on od.order_id = o.order_id
join products p on od.product_id = p.product_id;

