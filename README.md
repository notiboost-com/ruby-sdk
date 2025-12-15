# NotiBoost Ruby SDK

Official Ruby SDK for NotiBoost - Notification Orchestration Platform.

## Installation

```bash
gem install notiboost
```

Or add to your `Gemfile`:

```ruby
gem 'notiboost'
```

## Requirements

- Ruby 2.7 or higher

## Quick Start

```ruby
require 'notiboost'

client = NotiBoost::Client.new(
  api_key: 'YOUR_API_KEY'
)

# Send an event
result = client.events.ingest(
  event_name: 'order_created',
  event_id: 'evt_001',
  occurred_at: Time.now.iso8601,
  user_id: 'u_123',
  properties: {
    order_id: 'A001',
    amount: 350000
  }
)

puts "Trace ID: #{result['trace_id']}"
```

## API Reference

### Constructor

```ruby
NotiBoost::Client.new(api_key:, base_url: nil, timeout: 30, retries: 3)
```

**Parameters:**
- `api_key` (string, required) - Your NotiBoost API key
- `base_url` (string, optional) - Custom API base URL (default: `https://api.notiboost.com`)
- `timeout` (integer, optional) - Request timeout in seconds (default: `30`)
- `retries` (integer, optional) - Number of retry attempts (default: `3`)

### Events

#### `events.ingest(event)`

Ingest a single event.

```ruby
result = client.events.ingest(
  event_name: 'order_created',
  event_id: 'evt_001',
  occurred_at: Time.now.iso8601,
  user_id: 'u_123',
  properties: {
    order_id: 'A001',
    amount: 350000
  }
)
```

#### `events.ingest_batch(events)`

Ingest multiple events in a single request.

```ruby
result = client.events.ingest_batch([
  {
    event_name: 'order_created',
    event_id: 'evt_001',
    user_id: 'u_123',
    properties: { order_id: 'A001' }
  },
  {
    event_name: 'payment_success',
    event_id: 'evt_002',
    user_id: 'u_123',
    properties: { order_id: 'A001' }
  }
])
```

### Users

#### `users.create(user)`

Create a new user.

```ruby
client.users.create(
  user_id: 'u_123',
  name: 'Nguyễn Văn A',
  email: 'user@example.com',
  phone: '+84901234567',
  properties: {
    segment: 'vip',
    preferred_channel: 'zns'
  }
)
```

#### `users.get(user_id)`

Get user by ID.

```ruby
user = client.users.get('u_123')
```

#### `users.update(user_id, data)`

Update user.

```ruby
client.users.update('u_123', name: 'Nguyễn Văn B')
```

#### `users.delete(user_id)`

Delete user.

```ruby
client.users.delete('u_123')
```

#### `users.set_channel_data(user_id, channel_data)`

Set channel data for user.

```ruby
client.users.set_channel_data('u_123',
  email: 'user@example.com',
  phone: '+84901234567',
  push_token: 'fcm_token_abc123',
  push_platform: 'android',
  zns_oa_id: '123456789'
)
```

#### `users.set_preferences(user_id, preferences)`

Set user notification preferences.

```ruby
client.users.set_preferences('u_123',
  channels: {
    zns: { enabled: true },
    email: { enabled: true },
    sms: { enabled: true },
    push: { enabled: true }
  },
  categories: {
    order: { enabled: true },
    marketing: { enabled: false }
  }
)
```

#### `users.create_batch(users)`

Create multiple users in a single request.

```ruby
client.users.create_batch([
  {
    user_id: 'u_123',
    name: 'Nguyễn Văn A',
    email: 'user1@example.com',
    phone: '+84901234567'
  },
  {
    user_id: 'u_124',
    name: 'Trần Thị B',
    email: 'user2@example.com',
    phone: '+84901234568',
    push_token: 'fcm_token_xyz789',
    push_platform: 'ios'
  }
])
```

### Flows

#### `flows.create(flow)`

Create a notification flow.

```ruby
client.flows.create(
  name: 'order_confirmation',
  description: 'Send order confirmation via ZNS',
  rules: [
    {
      condition: "event_name == 'order_created'",
      action: 'send_zns'
    }
  ],
  channels: ['zns'],
  template_id: 'tpl_order_confirm'
)
```

### Templates

#### `templates.create(template)`

Create a template.

```ruby
client.templates.create(
  name: 'order_confirmation_zns',
  channel: 'zns',
  content: {
    header: 'Xác nhận đơn hàng',
    body: 'Đơn hàng {{order_id}} đã được xác nhận. Tổng tiền: {{amount}} VNĐ',
    footer: 'Cảm ơn bạn đã mua sắm'
  },
  variables: ['order_id', 'amount']
)
```

#### `templates.list(options)`

List templates.

```ruby
templates = client.templates.list(channel: 'zns')
```

#### `templates.get(template_id)`

Get template by ID.

```ruby
template = client.templates.get('tpl_order_confirm')
```

#### `templates.update(template_id, data)`

Update template.

```ruby
client.templates.update('tpl_order_confirm',
  content: {
    body: 'Updated body content'
  }
)
```

### Webhooks

#### `webhooks.create(webhook)`

Create a webhook.

```ruby
client.webhooks.create(
  url: 'https://your-app.com/webhooks/notiboost',
  events: ['message.sent', 'message.delivered', 'message.failed'],
  secret: 'your_webhook_secret'
)
```

## Error Handling

```ruby
begin
  client.events.ingest(event)
rescue NotiBoost::Error => e
  case e.status_code
  when 429
    # Rate limit exceeded
    puts 'Rate limit exceeded, retrying...'
  when 401
    # Invalid API key
    puts 'Invalid API key'
  else
    puts "Error: #{e.message}"
  end
end
```

## Idempotency

Use `Idempotency-Key` header for idempotent requests:

```ruby
client.events.ingest(event, headers: {
  'Idempotency-Key' => 'unique-key-12345'
})
```

## Best Practices

1. Use singleton pattern for client instance
2. Store API key in environment variables
3. Handle exceptions properly
4. Use idempotency keys for critical operations

