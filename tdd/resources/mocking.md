# When to Mock

Mock at **system boundaries** only:

- External APIs (payment, email, etc.)
- Databases (sometimes - prefer test DB)
- Time/randomness
- File system (sometimes)

Don't mock:

- Your own classes/modules
- Internal collaborators
- Anything you control

## Designing for Mockability

At system boundaries, design interfaces that are easy to mock:

**1. Use dependency injection**

Pass external dependencies in rather than creating them internally:

```csharp
// Easy to mock
public interface IPaymentClient
{
    bool Charge(decimal amount);
}

public class PaymentService
{
    private readonly IPaymentClient _paymentClient;

    public PaymentService(IPaymentClient paymentClient)
    {
        _paymentClient = paymentClient;
    }

    public bool ProcessPayment(Order order)
    {
        return _paymentClient.Charge(order.Total);
    }
}

// Hard to mock
public class PaymentService
{
    public bool ProcessPayment(Order order)
    {
        var client = new StripeClient(Environment.GetEnvironmentVariable("STRIPE_KEY"));
        return client.Charge(order.Total);
    }
}
```

**2. Prefer SDK-style interfaces over generic fetchers**

Create specific functions for each external operation instead of one generic function with conditional logic:

```csharp
// GOOD: Each function is independently mockable
public interface IApiClient
{
    Task<User> GetUser(int id);
    Task<List<Order>> GetOrders(int userId);
    Task<Order> CreateOrder(OrderCreateRequest request);
}

public class ApiClient : IApiClient
{
    private readonly HttpClient _http;

    public ApiClient(HttpClient http)
    {
        _http = http;
    }

    public async Task<User> GetUser(int id)
    {
        return await _http.GetFromJsonAsync<User>($"/users/{id}");
    }

    public async Task<List<Order>> GetOrders(int userId)
    {
        return await _http.GetFromJsonAsync<List<Order>>($"/users/{userId}/orders");
    }

    public async Task<Order> CreateOrder(OrderCreateRequest request)
    {
        var response = await _http.PostAsJsonAsync("/orders", request);
        return await response.Content.ReadFromJsonAsync<Order>();
    }
}

// BAD: Mocking requires conditional logic inside the mock
public interface IApiClient
{
    Task<HttpResponseMessage> SendAsync(string endpoint, HttpMethod method, object? body = null);
}

public class ApiClient : IApiClient
{
    private readonly HttpClient _http;

    public ApiClient(HttpClient http)
    {
        _http = http;
    }

    public async Task<HttpResponseMessage> SendAsync(string endpoint, HttpMethod method, object? body = null)
    {
        var request = new HttpRequestMessage(method, endpoint);

        if (body != null)
        {
            request.Content = JsonContent.Create(body);
        }

        return await _http.SendAsync(request);
    }
}
```

The SDK approach means:
- Each mock returns one specific shape
- No conditional logic in test setup
- Easier to see which endpoints a test exercises
- Type safety per endpoint
