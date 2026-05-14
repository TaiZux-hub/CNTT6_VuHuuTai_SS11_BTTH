use rikkeiclinicdb;
-- bài phân tích có tha khảo AI

-- phân tích i/o
-- input:
-- p_patient_id
-- p_medicine_id
-- p_quantity
-- p_discount_code
-- output:
-- p_message (out)
-- dùng out vì thông báo được tạo sau khi xử lý procedure

-- luồng xử lý
-- 1. nhận dữ liệu từ backend
-- 2. lấy giá thuốc và tồn kho
-- 3. kiểm tra tồn kho
-- 4. nếu đủ:
--      trừ kho
--      tính tiền
--      áp dụng mã giảm giá
--      cộng vào total_due
--      trả thông báo thành công
-- 5. nếu không đủ:
--      chặn giao dịch
--      trả thông báo thất bại

create table medicines (
    medicine_id int primary key,
    name varchar(100),
    price decimal(18,2),
    stock int
);

create table patient_invoices (
    patient_id int primary key,
    total_due decimal(18,2)
);

insert into medicines values
(1, 'panadol', 5000, 100),
(2, 'amoxicillin', 10000, 5);

insert into patient_invoices values
(1, 0),
(2, 0);

drop procedure if exists processprescription;

delimiter //

create procedure processprescription (
    in p_patient_id int,
    in p_medicine_id int,
    in p_quantity int,
    in p_discount_code varchar(50),
    out p_message varchar(100)
)
begin

    declare v_price decimal(18,2);
    declare v_stock int;
    declare v_total decimal(18,2);

    select price, stock
    into v_price, v_stock
    from medicines
    where medicine_id = p_medicine_id;

    if v_stock < p_quantity then

        set p_message = 'that bai: kho khong du thuoc';

    else

        update medicines
        set stock = stock - p_quantity
        where medicine_id = p_medicine_id;

        set v_total = p_quantity * v_price;

        if p_discount_code = 'NV-RIKKEI' then
            set v_total = v_total * 0.5;
        end if;

        update patient_invoices
        set total_due = total_due + v_total
        where patient_id = p_patient_id;

        set p_message = 'thanh cong: da xu ly don thuoc';

    end if;

end //

delimiter ;

-- case 1: kê đơn bình thường
call processprescription(1, 1, 2, null, @msg);
select @msg;

-- case 2: có mã giảm giá
call processprescription(1, 1, 4, 'NV-RIKKEI', @msg);
select @msg;

-- case 3: vượt tồn kho
call processprescription(2, 2, 10, null, @msg);
select @msg;