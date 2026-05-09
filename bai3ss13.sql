USE ss13;

-- Phân tích và giải pháp 
CREATE TABLE Price_Changes_Log (
    log_id INT AUTO_INCREMENT PRIMARY KEY,
    medicine_id INT NOT NULL,
    old_price DECIMAL(18,2) NOT NULL,
    new_price DECIMAL(18,2) NOT NULL,
    status_change VARCHAR(20) NOT NULL,
    difference_amount DECIMAL(18,2) NOT NULL,
    changed_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (medicine_id) REFERENCES Medicines(medicine_id)
);
/* Dùng before update để chặn nếu giá trị mới không hợp lệ rồi dùng old 
để lấy giá cũ , new lấy giá mới 
Nếu NEW.price > OLD.price => Ghi log 'TĂNG GIÁ'
	NEW.price < OLD.price => Ghi log 'GIẢM GIÁ'
	NEW.price = OLD.price => Không ghi log
*/
-- Triển khai 
DELIMITER //

CREATE TRIGGER TrackMedicinePriceChanges

BEFORE UPDATE ON Medicines

FOR EACH ROW

BEGIN
	IF NEW.price <= 0 THEN
        SIGNAL SQLSTATE '45000'
			SET MESSAGE_TEXT = 'Lỗi: Giá thuốc mới không hợp lệ';
    END IF;
    
    IF NEW.price > OLD.price THEN
		INSERT INTO Price_Changes_Log ( medicine_id,old_price,new_price,status_change,difference_amount)
        VALUES ( OLD.medicine_id,OLD.price,NEW.price,'TĂNG GIÁ',NEW.price - OLD.price);
	END IF;	
	
    IF NEW.price < OLD.price THEN
        INSERT INTO Price_Changes_Log (medicine_id,old_price,new_price,status_change,difference_amount)
        VALUES (OLD.medicine_id,OLD.price,NEW.price,'GIẢM GIÁ',OLD.price - NEW.price);
    END IF;
    
END //

DELIMITER ;

-- Kiểm thử 

UPDATE Medicines
SET price = 20000
WHERE medicine_id = 1;

UPDATE Medicines
SET price = 12000
WHERE medicine_id = 1;

UPDATE Medicines
SET stock = 300
WHERE medicine_id = 1;

UPDATE Medicines
SET price = -5000
WHERE medicine_id = 1;