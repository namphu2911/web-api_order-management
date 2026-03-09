namespace web_api_order_management.DTO;

public class CustomerCreateDTO
{
    public string FullName { get; set; } = null!;
    public string Email { get; set; } = null!;
    public string? Phone { get; set; }
}

public class CustomerUpdateDTO
{
    public string FullName { get; set; } = null!;
    public string Email { get; set; } = null!;
    public string? Phone { get; set; }
}
