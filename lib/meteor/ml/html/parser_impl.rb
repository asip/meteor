# -* coding: UTF-8 -*-
# frozen_string_literal: true

module Meteor
  module Ml
    module Html
      #
      # HTML parser (HTMLパーサ)
      #
      class ParserImpl < Meteor::Ml::Html4::ParserImpl
        # [Array] void elements (空要素)
        MATCH_TAG = %w[br hr img input meta base embed command keygen].freeze

        # [Array] non-nestable elements (入れ子にできない要素)
        MATCH_TAG_NNE = %w[
          texarea
          select
          option
          form
          fieldset
          figure
          figcaption
          video
          audio
          progress
          meter
          time
          ruby
          rt
          rp
          datalist
          output
        ].freeze

        # [Array] boolean attributes (論理値で指定する属性)
        ATTR_BOOL = %w[disabled readonly checked selected multiple required].freeze

        # [Array] elements with the disabled attribute (disabled属性のある要素)
        DISABLE_ELEMENT = %w[input textarea select optgroup fieldset].freeze

        # [Array] elements with the required attribute (required属性のある要素)
        REQUIRE_ELEMENT = %w[input textarea].freeze

        #
        # initializer (イニシャライザ)
        # @overload initialize
        # @overload initialize(ps)
        #  @param [Meteor::Parser] ps parser (パーサ)
        #
        def initialize(*args)
          super()
          @doc_type = Parser::HTML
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
        # analyze document , set content type (ドキュメントをパースし、コンテントタイプをセットする)
        #
        def analyze_content_type
          @error_check = false

          element_three('meta', 'charset', '[a-zA-Z0-9-]+', false)

          @error_check = true

          if @elm_
            @root.charset = @elm_.attr('charset')
            @root.charset = 'utf-8' unless @root.charset
          else
            @root.charset = 'utf-8'
          end

          @root.content_type = 'text/html'
        end

        private :analyze_content_type

        def boolean_attribute?(elm, attr_name)
          (match?('required', attr_name) && match?(REQUIRE_ELEMENT, elm.name)) || super
        end

        private :boolean_attribute?
      end
    end
  end
end
