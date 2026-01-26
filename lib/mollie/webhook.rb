module Mollie
  class Webhook < Base
    attr_accessor :id,
                  :name,
                  :url,
                  :event_types,
                  :created_at,
                  :_links

    alias links _links

    def self.embedded_resource_name(_parent_id = nil)
      'webhooks'
    end

    def self.resource_name(_parent_id = nil)
      'webhooks'
    end

    def created_at=(created_at)
      @created_at = begin
                      Time.parse(created_at.to_s)
                    rescue StandardError
                      nil
                    end
    end

    def test!(options = {})
      Client.instance.perform_http_call('POST', "webhooks/#{id}", 'test', {}, options)
    end
  end
end
