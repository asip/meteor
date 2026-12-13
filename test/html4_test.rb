# frozen_string_literal: true

require 'minitest/autorun'

require 'meteor'

class Html4Test < Minitest::Test # rubocop:disable Metrics/ClassLength
  def setup
    # Meteor::Elements.add(:html4,'ml/sample_4.html', 'UTF-8')
    Meteor::Elements.options = { type: :html4 }
    Meteor::Elements.add('ml/sample_html4.html')

    @root = Meteor::Elements.get('/ml/sample_html4')
  end

  def test_analyze
    assert_equal('utf-8', @root.charset)
    assert_equal('text/html', @root.content_type)
  end

  def test_element_attribute
    elm_hello = @root.element(id: 'hello')
    # elm_hello.attr(class: 'red')
    elm_hello['class'] = 'red'
    assert_equal('red', elm_hello['class'])
  end

  def test_element_contenct
    elm_hello2 = @root.element(id: 'hello2')
    # elm_hello2.content('Hello,Tester')
    elm_hello2.content = 'Hello,Tester'
    assert_equal('Hello,Tester', elm_hello2.content)
  end

  def test_element_attribute_boolean
    elm_text1 = @root.element(id: 'text1')
    # elm_text1.attr(value: めも')
    # elm_text1['value'] = 'めも'
    # elm_text1.attr(disabled: true)
    # elm_text1['disabled'] = true
    # elm_text1.attr(required: true)
    # elm_text1['required'] = true
    elm_text1.attrs = { value: 'メモ', disabled: true, readonly: true }
    assert_equal('メモ', elm_text1['value'])
    assert_equal('true', elm_text1['disabled'])
    assert_equal('true', elm_text1['readonly'])
  end

  def test_inline_loop # rubocop:disable Metrics/MethodLength
    elm_select2 = @root.element('select', id: 'select2')
    elm_select2['multiple'] = true
    elm_option2 = elm_select2.element('option', id: 'option2')
    co_elm = elm_option2.element
    10.times do |i|
      # co_elm.attr(value: i)
      co_elm['value'] = i
      # '<' +
      co_elm['selected'] = i == 1
      # co_elm.content(i)
      co_elm.content = i
      # co_elm.remove_attr('id')
      co_elm['id'] = nil
      co_elm.flash
    end
    @root.flash
    # rubocop:disable-next Layout/LineLength
    result = '<select id="select2" name="select2" multiple>
        <option value="0">0</option><option value="1" selected>1</option><option value="2">2</option><option value="3">3</option><option value="4">4</option><option value="5">5</option><option value="6">6</option><option value="7">7</option><option value="8">8</option><option value="9">9</option>
      </select>'
    assert_includes(@root.document, result)
  end

  def test_loop # rubocop:disable Metrics/AbcSize,Metrics/MethodLength
    elm_tr1 = @root.element('tr', id: 'loop')
    elm_ = @root.element(elm_tr1)
    elm_dt1_ = elm_.element(id: 'aa')
    elm_dt2_ = elm_.element(id: 'bb')
    elm_dt3_ = elm_.element(id: 'cc')
    10.times do |i|
      elm_['loop'] = i
      elm_dt1 = elm_dt1_.clone
      elm_dt2 = elm_dt2_.clone
      elm_dt3 = elm_dt3_.clone
      elm_dt1.content = i
      elm_dt2.content = i
      elm_dt3.content = i
      # "< \n" +
      elm_.flash
    end
    @root.flash
    result = '<tr id="loop" loop="0">
        <td id="aa">0</td><td id="bb">0</td><td id="cc">0</td>
      </tr><tr id="loop" loop="1">
        <td id="aa">1</td><td id="bb">1</td><td id="cc">1</td>
      </tr><tr id="loop" loop="2">
        <td id="aa">2</td><td id="bb">2</td><td id="cc">2</td>
      </tr><tr id="loop" loop="3">
        <td id="aa">3</td><td id="bb">3</td><td id="cc">3</td>
      </tr><tr id="loop" loop="4">
        <td id="aa">4</td><td id="bb">4</td><td id="cc">4</td>
      </tr><tr id="loop" loop="5">
        <td id="aa">5</td><td id="bb">5</td><td id="cc">5</td>
      </tr><tr id="loop" loop="6">
        <td id="aa">6</td><td id="bb">6</td><td id="cc">6</td>
      </tr><tr id="loop" loop="7">
        <td id="aa">7</td><td id="bb">7</td><td id="cc">7</td>
      </tr><tr id="loop" loop="8">
        <td id="aa">8</td><td id="bb">8</td><td id="cc">8</td>
      </tr><tr id="loop" loop="9">
        <td id="aa">9</td><td id="bb">9</td><td id="cc">9</td>
      </tr>'
    assert_includes(@root.document, result)
  end

  def test_search # rubocop:disable Metrics/AbcSize,Metrics/MethodLength
    elm_tr1 = @root.element('tr', id: 'loop')
    elm_ = @root.element(elm_tr1)
    elm_dt1_ = elm_.element(id: 'aa')
    elm_dt2_ = elm_.element(id: 'bb')
    elm_dt3_ = elm_.element(id: 'cc')
    10.times do |i|
      elm_['loop'] = i
      elm_dt1 = elm_dt1_.clone
      elm_dt2 = elm_dt2_.clone
      elm_dt3 = elm_dt3_.clone
      elm_dt1.content = i
      elm_dt2.content = i
      elm_dt3.content = i
      # "< \n" +
      elm_.flash
    end
    @root.flash
    elms = @root.elements('tr', id: 'loop')
    # elms = @root.elements("tr")
    # elms = @root.elements('input', id: 'radio1', type: 'radio')
    # elms = @root.css('input[id=radio1][type=radio]')
    elms.each_with_index do |elm, i|
      next unless i.zero?

      assert_equal('<tr id="loop" loop="0">
        <td id="aa">0</td><td id="bb">0</td><td id="cc">0</td>
      </tr>', elm.document)
      assert_equal(' id="loop" loop="0"', elm.attributes)
      assert_equal('
        <td id="aa">0</td><td id="bb">0</td><td id="cc">0</td>
      ', elm.mixed_content)
    end
  end

  # def test_search_and_update
  #  elms = @root.elements(id: 'sample')
  #  # elms = root.css('div')  # elms = root.css('div[class=test]')
  #  elms.each_with_index do |elm_, i|
  #    elm_['style'] = i.to_s
  #  end
  #  @root.flash
  #  result = '<div id="sample" style="0" >
  #    <div>test</div>
  #  </div>'
  #  assert_includes(@root.document, result)
  # end

  # def test_search_and_update_multiple / rubocop:disable Metrics/MethodLength
  #  elms = @root.css('div')
  #  elms.each_with_index do |elm_, i|
  #    elm_['style'] = i.to_s
  #  end
  #  @root.flash
  #  result = '<div id="sample" style="background-color: aliceblue;" >
  #    <div style="2">test</div>
  #  </div>
  #
  #  <div id="sample2" style="background-color: aliceblue;" class="test">
  #    <div style="3">test</div>
  #  </div>'
  #  assert_includes(@root.document, result)
  # end
end
