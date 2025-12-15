require 'net/http'
require 'json'
require 'uri'
require 'time'

module NotiBoost
  class Error < StandardError
    attr_reader :status_code, :response

    def initialize(message, status_code = 0, response = {})
      super(message)
      @status_code = status_code
      @response = response
    end
  end

  class Client
    attr_reader :events, :users, :flows, :templates, :webhooks

    def initialize(api_key:, base_url: nil, timeout: 30, retries: 3)
      raise ArgumentError, 'API key is required' if api_key.nil? || api_key.empty?

      @api_key = api_key
      @base_url = (base_url || 'https://api.notiboost.com').chomp('/')
      @timeout = timeout
      @retries = retries

      # Initialize resource clients
      @events = EventsClient.new(self)
      @users = UsersClient.new(self)
      @flows = FlowsClient.new(self)
      @templates = TemplatesClient.new(self)
      @webhooks = WebhooksClient.new(self)
    end

    def request(method, path, data = nil, options = {})
      uri = URI("#{@base_url}#{path}")
      http = Net::HTTP.new(uri.host, uri.port)
      http.use_ssl = uri.scheme == 'https'
      http.read_timeout = @timeout
      http.open_timeout = @timeout

      request_class = case method.upcase
                      when 'GET' then Net::HTTP::Get
                      when 'POST' then Net::HTTP::Post
                      when 'PUT' then Net::HTTP::Put
                      when 'DELETE' then Net::HTTP::Delete
                      else raise ArgumentError, "Unsupported HTTP method: #{method}"
                      end

      request = request_class.new(uri.path + (uri.query ? "?#{uri.query}" : ''))
      request['Authorization'] = "Bearer #{@api_key}"
      request['Content-Type'] = 'application/json'

      if options[:headers]
        options[:headers].each { |k, v| request[k] = v }
      end

      if data && (method == 'POST' || method == 'PUT')
        request.body = data.to_json
      end

      last_error = nil
      (0..@retries).each do |attempt|
        begin
          response = http.request(request)

          if response.code.to_i >= 200 && response.code.to_i < 300
            return response.body.empty? ? {} : JSON.parse(response.body)
          elsif response.code.to_i == 429 && attempt < @retries
            # Rate limit - wait and retry
            retry_after = response['Retry-After']&.to_i || 1
            sleep(retry_after)
            next
          else
            error_data = response.body.empty? ? {} : JSON.parse(response.body)
            raise Error.new(
              error_data['message'] || "HTTP #{response.code}",
              response.code.to_i,
              error_data
            )
          end
        rescue => e
          last_error = e
          if attempt < @retries && !e.is_a?(Error)
            sleep(2 ** attempt) # Exponential backoff
            next
          end
          raise e
        end
      end

      raise last_error if last_error
    end
  end

  class EventsClient
    def initialize(client)
      @client = client
    end

    def ingest(event, options = {})
      event[:occurred_at] ||= Time.now.iso8601
      @client.request('POST', '/api/v1/events', event, options)
    end

    def ingest_batch(events, options = {})
      @client.request('POST', '/api/v1/events/batch', { events: events }, options)
    end
  end

  class UsersClient
    def initialize(client)
      @client = client
    end

    def create(user, options = {})
      @client.request('POST', '/api/v1/users', user, options)
    end

    def get(user_id, options = {})
      @client.request('GET', "/api/v1/users/#{user_id}", nil, options)
    end

    def update(user_id, data, options = {})
      @client.request('PUT', "/api/v1/users/#{user_id}", data, options)
    end

    def delete(user_id, options = {})
      @client.request('DELETE', "/api/v1/users/#{user_id}", nil, options)
    end

    def set_channel_data(user_id, channel_data, options = {})
      @client.request('PUT', "/api/v1/users/#{user_id}/channel_data", channel_data, options)
    end

    def set_preferences(user_id, preferences, options = {})
      @client.request('PUT', "/api/v1/users/#{user_id}/preferences", preferences, options)
    end

    def create_batch(users, options = {})
      @client.request('POST', '/api/v1/users/batch', { users: users }, options)
    end
  end

  class FlowsClient
    def initialize(client)
      @client = client
    end

    def create(flow, options = {})
      @client.request('POST', '/api/v1/flows', flow, options)
    end
  end

  class TemplatesClient
    def initialize(client)
      @client = client
    end

    def create(template, options = {})
      @client.request('POST', '/api/v1/templates', template, options)
    end

    def list(options = {})
      query = options.map { |k, v| "#{k}=#{URI.encode_www_form_component(v.to_s)}" }.join('&')
      path = query.empty? ? '/api/v1/templates' : "/api/v1/templates?#{query}"
      @client.request('GET', path)
    end

    def get(template_id, options = {})
      @client.request('GET', "/api/v1/templates/#{template_id}", nil, options)
    end

    def update(template_id, data, options = {})
      @client.request('PUT', "/api/v1/templates/#{template_id}", data, options)
    end
  end

  class WebhooksClient
    def initialize(client)
      @client = client
    end

    def create(webhook, options = {})
      @client.request('POST', '/api/v1/webhooks', webhook, options)
    end
  end
end

