# -* coding: UTF-8 -*-
# frozen_string_literal: true

module Meteor
  module Ml
    module Xhtml4
      #
      # XHTML4 parser (XHTML4パーサ)
      #
      class ParserImpl < Meteor::Core::Kernel
        BR = '<br/>'
        BR_RE = '<br\\/>'

        # [Array] boolean attributes (論理値で指定する属性)
        ATTR_BOOL = %w[disabled readonly checked selected multiple].freeze

        # DISABLE_ELEMENT = "input|textarea|select|optgroup"
        # [Array] element with disablled attribute (disabled属性のある要素)
        DISABLE_ELEMENT = %w[input textarea select optgroup].freeze
        # READONLY_TYPE = "text|password"
        # [Array] the type of an input element with a readonly attribute (readonly属性のあるinput要素のタイプ)
        READONLY_TYPE = %w[text password].freeze

        # RE_MATCH_TAG = Regexp.new(MATCH_TAG)

        #
        # initializer (イニシャライザ)
        # @overload initialize
        # @overload initialize(ps)
        #  @param [Meteor::Parser] ps parser (パーサ)
        #
        def initialize(*args)
          super()
          @doc_type = Parser::XHTML4
          case args.length
          when ZERO
            # initialize_zero
          when ONE
            initialize_one(args[0])
          else
            raise ArgumentError
          end
        end

        #
        # initializer (イニシャライザ)
        #
        # def initialize_zero
        # end
        #
        # private :initialize_zero

        #
        # initializer (イニシャライザ)
        # @param [Meteor::Parser] ps parser (パーサ)
        #
        def initialize_one(ps) # rubocop:disable Naming/MethodParameterName
          @root.document = String.new(ps.document)
          self.document_hook = String.new(ps.document_hook)
          @root.content_type = String.new(ps.root_element.content_type)
          @root.charset = ps.root_element.charset
          @root.newline = ps.root_element.newline
        end

        private :initialize_one

        #
        # analyze document (ドキュメントをパースする)
        #
        def analyze_ml
          super
          analyze_content_type
          @res = nil
        end

        private :analyze_ml

        #
        # get content type (コンテントタイプを取得する)
        # @return [String] content type (コンテントタイプ)
        #
        def content_type
          @root.content_type
        end

        #
        # analyze document , set content type (ドキュメントをパースし、コンテントタイプをセットする)
        #
        def analyze_content_type # rubocop:disable Metrics/CyclomaticComplexity,Metrics/MethodLength,Metrics/PerceivedComplexity
          @error_check = false

          element_three('meta', 'http-equiv', 'Content-Type')

          @error_check = true

          if @elm_
            content = @elm_.attr('content')
            content_arr = content&.split(';')
            @root.content_type = content_arr&.at(0) || ''
            @root.charset = content_arr&.at(1)&.split('=')&.at(1) || '' # rubocop:disable Style/SafeNavigationChainLength
          else
            @root.content_type = ''
          end
        end

        private :analyze_content_type

        def boolean_attribute?(elm, attr_name) # rubocop:disable Metrics/CyclomaticComplexity
          tag = elm.name.downcase
          case attr_name.downcase
          when 'selected' then tag == 'option'
          when 'multiple' then tag == 'select'
          when 'disabled' then self.class::DISABLE_ELEMENT.include?(tag)
          when 'checked' then tag == 'input' && match?('radio', get_type(elm))
          when 'readonly'
            tag == 'textarea' || (tag == 'input' && match?(READONLY_TYPE, get_type(elm)))
          end
        end

        private :boolean_attribute?

        def edit_attrs_(elm, attr_name, attr_value)
          return super unless boolean_attribute?(elm, attr_name)

          if match?('true', attr_value)
            super(elm, attr_name, attr_name)
          elsif match?('false', attr_value)
            remove_attrs_(elm, attr_name)
          end
        end

        private :edit_attrs_

        def get_attr_value_(elm, attr_name)
          return super unless boolean_attribute?(elm, attr_name)

          value = super
          return 'false' unless value

          value == attr_name ? 'true' : value
        end

        private :get_attr_value_

        def get_type(elm)
          unless elm.type_value
            elm.type_value = get_attr_value(elm, 'type')
            elm.type_value = get_attr_value(elm, 'TYPE') unless elm.type_value
          end

          elm.type_value.to_s
        end

        private :get_type

        #
        # get attribute map (属性マップを取得する)
        # @param [Meteor::Element] elm element (要素)
        # @return [Meteor::AttributeMap] attribute map (属性マップ)
        #
        def get_attr_map(elm)
          attrs = Meteor::AttributeMap.new

          each_attribute(elm) do |a, b|
            if match?(self.class::ATTR_BOOL, a) && a == b
              attrs.store(a, 'true')
            else
              attrs.store(a, unescape(b))
            end
          end

          attrs.recordable = true

          attrs
        end

        private :get_attr_map
      end
    end
  end
end
