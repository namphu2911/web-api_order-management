using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using web_api_order_management.DTO;
using web_api_order_management.Models;

namespace web_api_order_management.Controllers;

[Route("api/[controller]")]
[ApiController]
public class CustomerController : ControllerBase
{
    private readonly ApplicationContext _context;

    public CustomerController(ApplicationContext context)
    {
        _context = context;
    }

    [HttpGet("{customerId}/orders")]
    public IActionResult GetCustomerOrders(int customerId)
    {
        var orders = _context.Orders
            .FromSqlRaw("EXEC GetCustomerOrders @CustomerId = {0}", customerId)
            .ToList();

        return Ok(orders);
    }
}
