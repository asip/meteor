# -* coding: UTF-8 -*-
# frozen_string_literal: true

module Meteor
  module Ml
    module Html4
      #
      # HTML4 parser (HTML4パーサ)
      #
      class ParserImpl < Meteor::Core::Kernel # rubocop:disable Metrics/ClassLength
        BR = '<br>'
        BR_RE = BR

        # MATCH_TAG = "br|hr|img|input|meta|base"

        # [Array] void elemets (空要素)
        MATCH_TAG = %w[br hr img input meta base].freeze

        # [Array] non-nestable elements (入れ子にできない要素)
        MATCH_TAG_NNE = %w[texarea select option form fieldset].freeze

        # [Array] boolean attributes (論理値で指定する属性)
        ATTR_BOOL = %w[disabled readonly checked selected multiple].freeze

        # DISABLE_ELEMENT = "input|textarea|select|optgroup"

        # [Array] elements with the disabled attribute (disabled属性のある要素)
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
          @doc_type = Parser::HTML4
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
        # @return [String] conent type (コンテントタイプ)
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

        protected :analyze_content_type

        #
        # get element using tag name (要素のタグ名で検索し、要素を取得する)
        # @param [String] name tag name (タグ名)
        # @return [Meteor::Element] element (要素)
        #
        def element_one(name)
          quote_name(name)

          # case of void element (空要素の場合(<->内容あり要素の場合))
          if match?(MATCH_TAG, name)
            element_one_void(name)
          else
            element_one_normal(name)
          end

          @elm_
        end

        private :element_one

        def element_one_void(name)
          # void element search pattern (空要素検索用パターン)
          @pattern_cc = "<#{@_name}(#{@_attr_pattern})>"
          # @pattern_cc = "<#{@_name}(|\\s[^<>]*)>"
          @pattern = Meteor::Core::Util::PatternCache.get(@pattern_cc)
          @res = @pattern.match(@root.document)
          if @res
            element_void_one(name)
          else
            puts(Meteor::Exception::NoSuchElementException.new(name).message) if @error_check

            @elm_ = nil
          end
        end

        private :element_one_void

        def element_one_normal(name)
          # normal element search pattern (内容あり要素検索用パターン()
          @pattern_cc = normal_element_pattern

          @pattern = Meteor::Core::Util::PatternCache.get(@pattern_cc)
          # search of normal element (内容あり要素検索)
          @res = @pattern.match(@root.document)
          # case of normal element (内容あり要素の場合)
          if @res
            @on_search = true
            element_normal_one(name)
          else
            puts(Meteor::Exception::NoSuchElementException.new(name).message) if @error_check

            @elm_ = nil
          end
        end

        def element_void_one(name)
          @elm_ = Meteor::Element.new(name)
          # attribute (属性)
          @elm_.attributes = @res[1]
          # void element search pattern (空要素検索用パターン)
          @elm_.pattern = @pattern_cc

          @elm_.document = @res[0]

          @elm_.parser = self
        end

        private :element_void_one

        #
        # get element using tag name and attribute(name="value") (要素のタグ名、属性(属性名="属性値")で検索し、要素を取得する)
        # @param [String] name tag name (タグ名)
        # @param [String] attr_name attribute name (属性名)
        # @param [String] attr_value attribute value (属性値)
        # @param [true,false] quote quote flag (クオート・フラグ)
        # @return [Meteor::Element] element (要素)
        #
        def element_three(name, attr_name, attr_value, quote = true) # rubocop:disable Style/OptionalBooleanParameter
          quote_name(name)
          quote_attribute(attr_name, attr_value, quote)

          # case of void element (空要素の場合(<->内容あり要素の場合))
          if match?(MATCH_TAG, name)
            element_three_void(name, attr_name, attr_value)
          else
            element_three_normal(name, attr_name, attr_value)
          end

          @elm_
        end

        private :element_three

        def element_three_void(name, attr_name, attr_value)
          # void element search pattern (空要素検索パターン)
          @pattern_cc = "<#{@_name}(#{@_attr_pattern})>"

          @pattern = Meteor::Core::Util::PatternCache.get(@pattern_cc)
          # void element search (空要素検索)
          @res = @pattern.match(@root.document)
          if @res
            element_void_three(name)
          else
            puts(Meteor::Exception::NoSuchElementException.new(name, attr_name, attr_value).message) if @error_check

            @elm_ = nil
          end
        end

        private :element_three_void

        def element_void_three(name)
          element_void_three_one(name, '>')
        end

        private :element_void_three

        def element_three_normal(name, attr_name, attr_value)
          # normal element search pattern (内容あり要素検索パターン)
          @pattern_cc = normal_element_pattern

          @pattern = Meteor::Core::Util::PatternCache.get(@pattern_cc)
          # search of normal element (内容あり要素検索)
          @res = @pattern.match(@root.document)

          @res = element_normal_three_two if !@res && !match?(MATCH_TAG_NNE, name)

          if @res
            element_normal_three_one(name)
          else
            puts(Meteor::Exception::NoSuchElementException.new(name, attr_name, attr_value).message) if @error_check

            @elm_ = nil
          end
        end

        private :element_three_normal

        #
        # get element using attribute(name="value") (属性(属性名="属性値")で検索し、要素を取得する)
        # @param [String] attr_name attribute name (属性名)
        # @param [String] attr_value attribute value (属性値)
        # @return [Meteor::Element] element (要素)
        #
        def element_two(attr_name, attr_value) # rubocop:disable Metrics/MethodLength
          quote_attribute(attr_name, attr_value)

          element_pattern_two

          @pattern = Meteor::Core::Util::PatternCache.get(@pattern_cc)
          @res = @pattern.match(@root.document)

          if @res
            element_three(@res[1], attr_name, attr_value)
          else
            puts(Meteor::Exception::NoSuchElementException.new(attr_name, attr_value).message) if @error_check

            @elm_ = nil
          end

          @elm_
        end

        private :element_two

        #
        # get element using tag name and attribute1,2(name="value") (要素のタグ名と属性1・属性2(属性名="属性値")で検索し、要素を取得する)
        # @param [String] name tag name (タグ名)
        # @param [String] attr_name1 attribute name1 (属性名1)
        # @param [String] attr_value1 attribute value1 (属性値1)
        # @param [String] attr_name2 attribute name2 (属性名2)
        # @param [String] attr_value2 attribute value2 (属性値2)
        # @return [Meteor::Element] element (要素)
        #
        def element_five(name, attr_name1, attr_value1, attr_name2, attr_value2)
          quote_name(name)
          quote_attribute_one_two(attr_name1, attr_value1, attr_name2, attr_value2)

          # case of void element (空要素の場合(<->内容あり要素の場合))
          if match?(MATCH_TAG, name)
            element_five_void(name, attr_name1, attr_value1, attr_name2, attr_value2)
          else
            element_five_normal(name, attr_name1, attr_value1, attr_name2, attr_value2)
          end

          @elm_
        end

        private :element_five

        def element_five_void(name, attr_name1, attr_value1, attr_name2, attr_value2) # rubocop:disable Metrics/MethodLength
          # void element search pattern (空要素検索パターン)
          @pattern_cc = "<#{@_name}(#{@_attr_pattern})>"

          @pattern = Meteor::Core::Util::PatternCache.get(@pattern_cc)
          # void element search (空要素検索)
          @res = @pattern.match(@root.document)

          if @res
            element_void_five(name)
          else
            if @error_check
              puts(
                Meteor::Exception::NoSuchElementException
                  .new(name, attr_name1, attr_value1, attr_name2, attr_value2)
                  .message
              )
            end

            @elm_ = nil
          end
        end

        private :element_five_void

        def element_five_normal(name, attr_name1, attr_value1, attr_name2, attr_value2) # rubocop:disable Metrics/MethodLength
          # normal element search pattern (内容あり要素検索パターン)
          @pattern_cc = normal_element_pattern

          @pattern = Meteor::Core::Util::PatternCache.get(@pattern_cc)
          # search of normal element (内容あり要素検索)
          @res = @pattern.match(@root.document)

          @res = element_normal_five_two if !@res && !match?(MATCH_TAG_NNE, name)

          if @res
            element_normal_five_one(name)
          else
            if @error_check
              puts(
                Meteor::Exception::NoSuchElementException
                  .new(name, attr_name1, attr_value1, attr_name2, attr_value2)
                  .message
              )
            end

            @elm_ = nil
          end
        end

        private :element_five_normal

        #
        # get element using attribute1,2(name="value") (属性1・属性2(属性名="属性値")で検索し、要素を取得する)
        #
        # @param [String] attr_name1 attribute name1 (属性名1)
        # @param [String] attr_value1 attribute value1 (属性値1)
        # @param [String] attr_name2 attribute name2 (属性名2)
        # @param [String] attr_value2 attribute value2 (属性値2)
        # @return [Meteor::Element] element (要素)
        #
        def element_four(attr_name1, attr_value1, attr_name2, attr_value2) # rubocop:disable Metrics/MethodLength
          quote_attribute_one_two(attr_name1, attr_value1, attr_name2, attr_value2)

          element_pattern_two

          @pattern = Meteor::Core::Util::PatternCache.get(@pattern_cc)

          @res = @pattern.match(@root.document)

          if @res
            element_five(@res[1], attr_name1, attr_value1, attr_name2, attr_value2)
          else
            if @error_check
              puts(
                Meteor::Exception::NoSuchElementException.new(attr_name1, attr_value1, attr_name2, attr_value2).message
              )
            end

            @elm_ = nil
          end

          @elm_
        end

        private :element_four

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
            append_attribute(elm, attr_name) unless attribute_match(elm, attr_name)
          elsif match?('false', attr_value)
            remove_attrs_(elm, attr_name)
          end
        end

        private :edit_attrs_

        def edit_document_one(elm)
          edit_document_two(elm, '>')
        end

        private :edit_document_one

        def get_attr_value_(elm, attr_name)
          return super unless boolean_attribute?(elm, attr_name)

          attribute_match(elm, attr_name) ? 'true' : 'false'
        end

        private :get_attr_value_

        def get_type(elm)
          unless elm.type_value
            elm.type_value = get_attr_value_(elm, 'type')
            elm.type_value = get_attr_value_(elm, 'TYPE') unless elm.type_value
          end

          elm.type_value.to_s
        end

        private :get_type

        def attribute_match(elm, attr_name)
          return super unless match?(self.class::ATTR_BOOL, attr_name)

          elm.attributes.scan(RE_GET_ATTRS_MAP) do |name, _value|
            return Regexp.last_match if name.casecmp?(attr_name)
          end
          nil
        end

        private :attribute_match

        def each_attribute(elm)
          elm.attributes.scan(RE_GET_ATTRS_MAP) do |name, value|
            if match?(self.class::ATTR_BOOL, name)
              yield(name, 'true')
            elsif value
              yield(name, value[1...-1])
            end
          end
        end

        private :each_attribute
      end
    end
  end
end
