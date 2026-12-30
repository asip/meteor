# frozen_string_literal: true

require 'minitest/autorun'

require 'meteor'

class QuotedAttributesTest < Minitest::Test # rubocop:disable Metrics/ClassLength
  def parse(document, type = :html)
    Meteor::Parsers.new.add_template(type, 'test', document.dup).root_element
  end

  def test_read_attributes
    elm = parse(%q(<div title='say "hi"' name="O'Brien" value=''></div>)).element('div')
    assert_equal('say "hi"', elm['title'])
    assert_equal("O'Brien", elm['name'])
    assert_equal('', elm['value'])
    assert_equal({ 'title' => 'say "hi"', 'name' => "O'Brien", 'value' => '' }, elm.attrs)
    assert_equal('say "hi"', elm.attr_map['title'])
  end

  def test_edit_attributes
    root = parse(%q(<div id='one' title='old' class="test"></div>))
    elm = root.element(id: 'one')
    elm['title'] = %q(I'm"here")
    elm['id'] = nil
    elm['name'] = 'new'
    root.flash
    assert_equal(%q(<div title='I&apos;m&quot;here&quot;' class="test" name="new"></div>), root.document)
  end

  def test_attribute_map
    elm = parse(%q(<input type="text" value='old' name='test'>), :html4).element('input')
    attrs = elm.attr_map
    attrs['value'] = "O'Brien"
    attrs.delete('name')
    elm.attr_map = attrs
    assert_equal(%q(<input type="text" value='O&apos;Brien'>), elm.document)
  end

  def test_attribute_map_preserves_entities_and_spaces
    elm = parse(%q(<div title="A &amp; B" other='old'></div>)).element('div')
    attrs = elm.attr_map
    attrs['other'] = attrs['title']
    elm.attr_map = attrs
    assert_equal(%q(<div title="A &amp; B" other='A &amp; B'></div>), elm.document)
  end

  def test_find_mixed_quotes_in_either_order
    root = parse(%q(<div class="a" id='b'>1</div><div id="b" class='a'>2</div>))
    assert_equal('1', root.element(id: 'b', class: 'a').content)
    assert_equal(%w[1 2], root.css('div[class=a][id=b]').map(&:content))
    assert_equal(%w[1 2], root.css('#b').map(&:content))
  end

  def test_find_empty_and_embedded_quotes
    root = parse(%q(<input title='a "quote"' value='' name="O'Brien">))
    assert_equal("O'Brien", root.element('input', title: 'a "quote"', value: '')['name'])
    assert_equal('', root.element(name: "O'Brien")['value'])
  end

  def test_attribute_text_inside_a_value
    root = parse(%q(<div title='text id="target"' data-id='target'>1</div><div id='target'>2</div>))
    elm = root.element('div')
    assert_nil(elm['id'])
    elm['id'] = 'new'
    assert_equal(%q(<div title='text id="target"' data-id='target' id="new">1</div>), elm.document)
    assert_equal('2', root.element(id: 'target').content)
  end

  def test_closing_quote_must_match
    root = parse(%q(<div id='item"'>1</div><div id='item'>2</div>))
    assert_equal('2', root.element(id: 'item').content)
  end

  def test_update_multiple_elements
    root = parse(%q(<input name='a' value=""><input value='' name="a">), :html4)
    root.elements('input', name: 'a').each_with_index { |elm, i| elm['value'] = i }
    root.flash
    assert_equal(%q(<input name='a' value="0"><input value='1' name="a">), root.document)
  end

  def test_nested_elements
    root = parse(%q(<div class='a' id="b"><div id='c'>text</div></div>))
    assert_equal("<div id='c'>text</div>", root.element('div', id: 'b', class: 'a').content)
  end

  def test_self_closing_elements
    %i[xml xhtml4 xhtml].each do |type|
      root = parse(%q(<item id='one' value="old"/>), type)
      elm = root.element('item', value: 'old', id: 'one')
      elm['id'] = 'two'
      root.flash
      assert_equal(%q(<item id='two' value="old"/>), root.document)
    end
  end

  def test_append_before_closing_slash
    elm = parse("<input type='text'/>").element('input')
    elm['value'] = 'new'
    elm['required'] = true
    assert_equal(%q(<input type='text' value="new" required/>), elm.document)
  end

  def test_boolean_attributes
    %i[html xhtml].each do |type|
      elm = parse(%q(<input type='text' required='required' disabled="disabled"/>), type).element('input')
      assert_equal('true', elm['required'])
      elm['required'] = false
      assert_equal('false', elm['required'])
      assert_equal('true', elm['disabled'])
    end
  end

  def test_bare_and_quoted_boolean_attributes
    elm = parse("<input disabled type='radio' checked='checked'>", :html4).element('input')
    assert_equal('true', elm['checked'])
    assert_equal('true', elm['disabled'])
    elm['checked'] = false
    assert_equal("<input disabled type='radio'>", elm.document)
  end

  def test_charset
    assert_equal('shift-jis', parse("<meta charset='shift-jis'>").charset)
  end

  def test_comment_extension
    root = parse("<!-- @row id='list' -->text<!-- /@row -->")
    assert_equal('text', root.cxtag('list').content)
  end

  def test_quoted_text_is_not_markup
    elm = parse(%q(<input title='a > b disabled="disabled"' name="test">)).element('input')
    assert_equal('a > b disabled="disabled"', elm['title'])
    assert_equal('false', elm['disabled'])
    elm['disabled'] = false
    assert_equal(%q(<input title='a > b disabled="disabled"' name="test">), elm.document)
  end

  def test_literal_backslash_in_replacement
    root = parse(%q(<div id='one' title="old">C:\tmp\test</div>))
    root.element(id: 'one')['title'] = 'folder\1'
    root.flash
    assert_equal(%q(<div id='one' title="folder\1">C:\tmp\test</div>), root.document)
  end
end
