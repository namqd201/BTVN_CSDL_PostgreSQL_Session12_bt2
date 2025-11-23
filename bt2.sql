-- 1. Tạo bảng products
CREATE TABLE products (
    product_id SERIAL PRIMARY KEY,
    name VARCHAR(50),
    stock INT
);

-- 2. Tạo bảng sales
CREATE TABLE sales (
    sale_id SERIAL PRIMARY KEY,
    product_id INT REFERENCES products(product_id),
    quantity INT
);

-- Chèn dữ liệu sản phẩm mẫu
INSERT INTO products (name, stock) VALUES
('Áo thun cơ bản', 10), -- product_id = 1, stock = 10
('Quần jean', 5),       -- product_id = 2, stock = 5
('Giày thể thao', 1);   -- product_id = 3, stock = 1

SELECT * FROM products;

CREATE OR REPLACE FUNCTION check_stock_before_sale()
RETURNS TRIGGER 
LANGUAGE plpgsql
AS $$
DECLARE
    v_current_stock INT;
    v_product_name VARCHAR(50);
BEGIN
    -- 1. Lấy số lượng tồn kho hiện tại của sản phẩm được đặt hàng (NEW.product_id)
    SELECT stock, name INTO v_current_stock, v_product_name
    FROM products
    WHERE product_id = NEW.product_id;
    
    -- Kiểm tra nếu sản phẩm không tồn tại
    IF NOT FOUND THEN
        RAISE EXCEPTION 'LỖI: Product ID % không tồn tại.', NEW.product_id;
    END IF;

    -- 2. Kiểm tra tồn kho
    IF NEW.quantity > v_current_stock THEN
        -- Nếu số lượng đặt lớn hơn tồn kho, hủy bỏ INSERT và báo lỗi
        RAISE EXCEPTION 'LỖI TỒN KHO: Không đủ hàng cho sản phẩm "%" (ID: %). Cần %, nhưng chỉ còn %.', 
                        v_product_name, NEW.product_id, NEW.quantity, v_current_stock;
    END IF;

    -- Nếu đủ hàng, Trigger sẽ trả về NEW để cho phép INSERT tiếp tục
    RETURN NEW; 
END;
$$;

CREATE TRIGGER check_stock_trigger
BEFORE INSERT ON sales
FOR EACH ROW
EXECUTE FUNCTION check_stock_before_sale();

INSERT INTO sales (product_id, quantity) VALUES (1, 3);

SELECT * FROM sales ORDER BY sale_id DESC LIMIT 1;

INSERT INTO sales (product_id, quantity) VALUES (2, 8);