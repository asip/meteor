# frozen_string_literal: true

require 'minitest/autorun'
require 'meteor'

class ElementSearchTest < Minitest::Test
  PREFIX = ('<p class="row">記事</p>' * 200).freeze

  def parse(markup, type = :html)
    Meteor::Parsers.new.add_template(type, 'test', PREFIX + markup).root_element
  end

  def test_quoted_literal_near_end
    root = parse(%q(<div title='a > b' id = "item.1+" class='row'>ok</div>))
    assert_equal('ok', root.element(id: 'item.1+').content)
    assert_equal('ok', root.element('div', class: 'row', id: 'item.1+').content)
    assert_equal('ok', root.element(id: 'item.1+', class: 'row').content)
    assert_equal(200, root.elements('p').size)
  end

  def test_angle_bracket_in_preceding_value
    root = parse(%q(<div title='x < y' id="target">ok</div>))
    assert_equal('ok', root.element(id: 'target').content)
  end

  def test_repeated_value_and_embedded_attribute
    root = parse(%q(<div title='id="target"'>0</div><div id="target">1</div><div id='target'>2</div>))
    assert_equal('1', root.element(id: 'target').content)
    assert_equal(%w[1 2], root.css('#target').map(&:content))
  end

  def test_nested_attributes_and_content
    root = parse(%q(<div id="outer"><div id='inner'>ok</div></div>))
    elm = root.css('#outer').first
    assert_equal('outer', elm['id'])
    assert_equal("<div id='inner'>ok</div>", elm.content)
    elm['id'] = 'new'
    root.flash
    assert_equal('new', root.element(id: 'new')['id'])
  end

  def test_self_closing_tags
    root = parse(%q(<item id='one'/><item id="two"/>), :xml)
    assert_equal('two', root.element('item', id: 'two')['id'])
    assert_equal(%w[one two], root.elements('item').map { |elm| elm['id'] })
  end

  def test_mixed_encodings_with_missing_value
    root = parse('<div></div>')
    assert_raises(Encoding::CompatibilityError) do
      root.element('div', id: 'missing', class: 'あ'.encode('Shift_JIS'))
    end
  end
end
