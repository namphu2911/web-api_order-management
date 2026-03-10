using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using web_api_order_management.DTO;
using web_api_order_management.Models;

namespace web_api_order_management.Controllers;

[Route("api/[controller]")]
[ApiController]
public class OrderController : ControllerBase
{
    private readonly ApplicationContext _context;

    public OrderController(ApplicationContext context)
    {
        _context = context;
    }

    [HttpGet]
    public async Task<ActionResult<IEnumerable<OrderResponseDTO>>> GetOrders()
    {
        return await _context.Orders
            .Select(o => new OrderResponseDTO
            {
                Id = o.Id,
                CustomerId = o.CustomerId,
                OrderDate = o.OrderDate,
                TotalAmount = o.TotalAmount
            })
            .ToListAsync();
    }

    [HttpPost]
    public async Task<ActionResult<OrderResponseDTO>> CreateOrder(OrderCreateRequest dto)
    {
        var order = _context.Orders
            .FromSqlRaw("EXEC CreateOrder @CustomerId = {0}", dto.CustomerId)
            .AsEnumerable()
            .FirstOrDefault();

        if (order == null)
            return BadRequest();

        // Map to response DTO
        var responseDto = new OrderResponseDTO
        {
            Id = order.Id,
            CustomerId = order.CustomerId,
            OrderDate = order.OrderDate,
            TotalAmount = order.TotalAmount
        };
        return Ok(responseDto);
    }

    [HttpPost("{orderId}/items")]
    public IActionResult AddItem(int orderId, AddOrderItemRequest request)
    {
        _context.Database.ExecuteSqlRaw(
            "EXEC AddProductToOrder @OrderId = {0}, @ProductId = {1}, @Quantity = {2}",
            orderId,
            request.ProductId,
            request.Quantity
        );

        return Ok(new { message = "Product added to order successfully" });
    }

    [HttpGet("{orderId}/total")]
    public IActionResult CalculateTotal(int orderId)
    {
        var result = _context.Orders
            .FromSqlRaw("EXEC CalculateOrderTotal @OrderId = {0}", orderId)
            .AsEnumerable()
            .FirstOrDefault();

        return Ok(result);
    }
}
