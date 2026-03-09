namespace web_api_order_management.DTO;

public class OrderCreateRequest
{
    public int CustomerId { get; set; }
}

public class AddOrderItemRequest
{
    public int ProductId { get; set; }
    public int Quantity { get; set; }
}

public class OrderUpdateDTO
{
    public decimal TotalAmount { get; set; }
}

public class OrderResponseDTO
{
    public int Id { get; set; }
    public int CustomerId { get; set; }
    public DateTime OrderDate { get; set; }
    public decimal TotalAmount { get; set; }
}
