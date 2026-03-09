namespace web_api_order_management.DTO;

public class OrderCreateDTO
{
    public int CustomerId { get; set; }
    public decimal TotalAmount { get; set; }
}

public class OrderUpdateDTO
{
    public decimal TotalAmount { get; set; }
}
