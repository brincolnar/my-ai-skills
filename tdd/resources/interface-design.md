# Interface Design for Testability

Good interfaces make testing natural:

1. **Accept dependencies, don't create them**

   ```csharp
   // Testable
    public class OrderProcessor
    {
        private readonly IPaymentGateway _gateway;

        public OrderProcessor(IPaymentGateway gateway)
        {
            _gateway = gateway;
        }

        public void ProcessOrder(Order order)
        {
            _gateway.ProcessPayment(order);
        }
    }

   // Hard to test
    public class OrderProcessor
    {
        public void ProcessOrder(Order order)
        {
            var gateway = new StripeGateway();
            gateway.ProcessPayment(order);
        }
    }
   ```

2. **Return results, don't produce side effects**

   ```csharp
   // Testable
    public class DiscountCalculator
    {
        public Discount CalculateDiscount(Cart cart)
        {
            // compute discount
            return new Discount { Amount = 10 };
        }
    }

   // Hard to test
    public class DiscountService
    {
        public void ApplyDiscount(Cart cart)
        {
            var discount = 10;
            cart.Total -= discount;
        }
    }
   ```

3. **Small surface area**
   - Fewer methods = fewer tests needed
   - Fewer params = simpler test setup
