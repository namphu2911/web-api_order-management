use OrderManagementDB

-- CreateOrder
CREATE PROCEDURE CreateOrder
    @CustomerId INT
AS
BEGIN

    IF NOT EXISTS (SELECT 1
    FROM Customers
    WHERE Id = @CustomerId)
BEGIN
        RAISERROR('Customer not found',16,1)
        RETURN
    END

    INSERT INTO Orders
        (CustomerId, OrderDate, TotalAmount)
    VALUES(@CustomerId, GETDATE(), 0)

    SELECT
        Id,
        CustomerId,
        OrderDate,
        TotalAmount
    FROM Orders
    WHERE Id = SCOPE_IDENTITY();

END


-- AddProductToOrder
CREATE PROCEDURE AddProductToOrder
    @OrderId INT,
    @ProductId INT,
    @Quantity INT
AS
BEGIN

    SET NOCOUNT ON;

    BEGIN TRY
        BEGIN TRANSACTION

        -- 1. Kiểm tra order tồn tại
        IF NOT EXISTS (SELECT 1
    FROM Orders
    WHERE Id = @OrderId)
        BEGIN
        RAISERROR('Order not found',16,1)
        ROLLBACK TRANSACTION
        RETURN
    END

        -- 2. Kiểm tra product tồn tại
        IF NOT EXISTS (SELECT 1
    FROM Products
    WHERE Id = @ProductId)
        BEGIN
        RAISERROR('Product not found',16,1)
        ROLLBACK TRANSACTION
        RETURN
    END

        -- 3. Không cho phép trùng product
        IF EXISTS (
            SELECT 1
    FROM OrderDetails
    WHERE OrderId = @OrderId AND ProductId = @ProductId
        )
        BEGIN
        RAISERROR('Product already exists in this order',16,1)
        ROLLBACK TRANSACTION
        RETURN
    END

        DECLARE @Stock INT
        DECLARE @Price DECIMAL(18,2)

        SELECT
        @Stock = StockQuantity,
        @Price = Price
    FROM Products
    WHERE Id = @ProductId

        -- 4. Kiểm tra tồn kho
        IF @Quantity > @Stock
        BEGIN
        RAISERROR('Not enough stock',16,1)
        ROLLBACK TRANSACTION
        RETURN
    END

        -- 5. Thêm OrderDetail
        INSERT INTO OrderDetails
        (OrderId, ProductId, Quantity, UnitPrice)
    VALUES(@OrderId, @ProductId, @Quantity, @Price)

        -- 6. Trừ tồn kho
        UPDATE Products
        SET StockQuantity = StockQuantity - @Quantity
        WHERE Id = @ProductId

        -- 7. Cập nhật tổng tiền
        UPDATE Orders
        SET TotalAmount = TotalAmount + (@Quantity * @Price)
        WHERE Id = @OrderId

        COMMIT TRANSACTION

    END TRY
    BEGIN CATCH

        IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION

        DECLARE @ErrorMessage NVARCHAR(4000)
        SET @ErrorMessage = ERROR_MESSAGE()

        RAISERROR(@ErrorMessage,16,1)

    END CATCH

END


-- CalculateOrderTotal
CREATE PROCEDURE CalculateOrderTotal
    @OrderId INT
AS
BEGIN

    SET NOCOUNT ON;

    -- Kiểm tra order tồn tại
    IF NOT EXISTS (SELECT 1
    FROM Orders
    WHERE Id = @OrderId)
    BEGIN
        RAISERROR('Order not found',16,1)
        RETURN
    END

    DECLARE @Total DECIMAL(18,2)

    -- Tính tổng tiền
    SELECT
        @Total = SUM(Quantity * UnitPrice)
    FROM OrderDetails
    WHERE OrderId = @OrderId

    -- Đồng bộ lại TotalAmount
    UPDATE Orders
    SET TotalAmount = ISNULL(@Total,0)
    WHERE Id = @OrderId

    -- Trả kết quả
    SELECT
        Id,
        CustomerId,
        OrderDate,
        ISNULL(@Total,0) AS TotalAmount
    FROM Orders
    WHERE Id = @OrderId

END


-- GetCustomerOrders
CREATE PROCEDURE GetCustomerOrders
    @CustomerId INT
AS
BEGIN

    SET NOCOUNT ON;

    -- Kiểm tra customer tồn tại
    IF NOT EXISTS (SELECT 1
    FROM Customers
    WHERE Id = @CustomerId)
    BEGIN
        RAISERROR('Customer not found',16,1)
        RETURN
    END

    -- Lấy danh sách order
    SELECT
        Id,
        CustomerId,
        OrderDate,
        TotalAmount
    FROM Orders
    WHERE CustomerId = @CustomerId
    ORDER BY OrderDate DESC

END