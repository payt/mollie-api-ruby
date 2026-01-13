module Mollie
  class UnmatchedCreditTransfer < Base
    STATUS_OPEN     = 'open'.freeze
    STATUS_MATCHED  = 'matched'.freeze
    STATUS_RETURNED = 'returned'.freeze
    STATUS_EXPIRED  = 'expired'.freeze

    attr_accessor :id,
                  :profile_id,
                  :amount,
                  :source,
                  :remittance_information,
                  :status,
                  :expires_at,
                  :created_at,
                  :_links

    alias links _links

    def self.embedded_resource_name(_parent_id = nil)
      'unmatched_credit_transfers'
    end

    def self.resource_name(_parent_id = nil)
      'unmatched-credit-transfers'
    end

    def open?
      status == STATUS_OPEN
    end

    def matched?
      status == STATUS_MATCHED
    end

    def returned?
      status == STATUS_RETURNED
    end

    def expired?
      status == STATUS_EXPIRED
    end

    def amount=(amount)
      @amount = Mollie::Amount.new(amount)
    end

    def source=(source)
      @source = OpenStruct.new(source) if source.is_a?(Hash)
    end

    def remittance_information=(remittance_information)
      if remittance_information.is_a?(Hash)
        @remittance_information = Util.nested_openstruct(remittance_information)
      end
    end

    def created_at=(created_at)
      @created_at = begin
                      Time.parse(created_at.to_s)
                    rescue StandardError
                      nil
                    end
    end

    def expires_at=(expires_at)
      @expires_at = begin
                      Time.parse(expires_at.to_s)
                    rescue StandardError
                      nil
                    end
    end

    def match!(payment_ids, options = {})
      data = { payment_ids: payment_ids }
      Client.instance.perform_http_call('POST', "unmatched-credit-transfers/#{id}", 'match', data, options)
    end

    def return!(options = {})
      Client.instance.perform_http_call('POST', "unmatched-credit-transfers/#{id}", 'return', {}, options)
    end
  end
end
