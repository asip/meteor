# frozen_string_literal: true

require 'minitest/autorun'

require 'meteor'

class XmlTest < Minitest::Test # rubocop:disable Metrics/ClassLength
  def setup
    Meteor::Elements.add(Meteor::XML, 'ml/sample.xml', 'UTF-8')
    @root = Meteor::Elements.get('/ml/sample')
  end

  def test_analyze
    assert_nil(@root.charset)
    assert_equal('text/xml', @root.content_type)
  end

  def test_element_attribute
    elm9 = @root.element('hamachi', id: 'aa', id2: 'bb')
    elm9['class'] = 'red'
    assert_equal('red', elm9['class'])
  end

  def test_element_contenct
    elm9 = @root.element('hamachi', id: 'aa', id2: 'bb')
    elm9.content = '\1'
    assert_equal('\1', elm9.content)
  end

  def test_inline_loop # rubocop:disable Metrics/MethodLength
    elm7 = @root.element('kobe')
    elm_ = @root.element(elm7)

    10.times do |i|
      elm_['momo'] = i
      elm_['eco'] = 'えま'
      # elm_["content"] = i.to_s
      elm_.content = i
      elm_.flash
    end
    @root.flash
    # rubocop:disable-next Layout/LineLength
    result = '<kobe momo="0" eco="えま">0</kobe><kobe momo="1" eco="えま">1</kobe><kobe momo="2" eco="えま">2</kobe><kobe momo="3" eco="えま">3</kobe><kobe momo="4" eco="えま">4</kobe><kobe momo="5" eco="えま">5</kobe><kobe momo="6" eco="えま">6</kobe><kobe momo="7" eco="えま">7</kobe><kobe momo="8" eco="えま">8</kobe><kobe momo="9" eco="えま">9</kobe>'
    assert_includes(@root.document, result)
  end

  def test_loop # rubocop:disable Metrics/AbcSize,Metrics/MethodLength
    elm1 = @root.element('test', manbo: 'manbo')

    elm_ = @root.element(elm1)
    elm5_ = elm_.element('tech')
    10.times do |i|
      elm_['manbo'] = i.to_s
      elm5 = elm5_.clone
      elm5['mono'] = i.to_s
      elm5.content = i.to_s
      elm_.flash
    end
    @root.flash
    result = '<test manbo="0">
    <tech mono="0">0</tech>
  </test><test manbo="1">
    <tech mono="1">1</tech>
  </test><test manbo="2">
    <tech mono="2">2</tech>
  </test><test manbo="3">
    <tech mono="3">3</tech>
  </test><test manbo="4">
    <tech mono="4">4</tech>
  </test><test manbo="5">
    <tech mono="5">5</tech>
  </test><test manbo="6">
    <tech mono="6">6</tech>
  </test><test manbo="7">
    <tech mono="7">7</tech>
  </test><test manbo="8">
    <tech mono="8">8</tech>
  </test><test manbo="9">
    <tech mono="9">9</tech>
  </test>
  <test manbo="mbo">
    <tech mono="mono">komaneti</tech>
  </test>
  <test manbo="mbo">
    <tech mono="mono2">komaneti</tech>
  </test>'
    assert_includes(@root.document, result)
  end

  def test_search # rubocop:disable Metrics/AbcSize,Metrics/MethodLength
    elm1 = @root.element('test', manbo: 'manbo')

    elm_ = @root.element(elm1)
    elm5_ = elm_.element('tech')
    10.times do |i|
      elm_['manbo'] = i.to_s
      elm5 = elm5_.clone
      elm5['mono'] = i.to_s
      elm5.content = i.to_s
      elm_.flash
    end
    @root.flash
    elms = @root.elements('test')
    elms.each_with_index do |elm, i|
      next unless i.zero?

      assert_equal('<test manbo="0">
    <tech mono="0">0</tech>
  </test>', elm.document)
      assert_equal(' manbo="0"', elm.attributes)
      assert_equal('
    <tech mono="0">0</tech>
  ', elm.mixed_content)
    end
  end

  def test_search_and_update
    elms = @root.elements(id: 'sample')
    # elms = root.css('div')  # elms = root.css('div[class=test]')
    elms.each_with_index do |elm_, i|
      elm_['style'] = i.to_s
    end
    @root.flash
    result = '<div id="sample" style="0" class="test">
      <div>test</div>
    </div>'
    assert_includes(@root.document, result)
  end

  def test_search_and_update_multiple # rubocop:disable Metrics/MethodLength
    elms = @root.css('div[class=test]')
    elms.each_with_index do |elm_, i|
      elm_['style'] = i.to_s
    end
    @root.flash
    result = '<div id="sample" style="0" class="test">
      <div>test</div>
    </div>

    <div id="sample2" style="1" class="test">
      <div>test</div>
    </div>'
    assert_includes(@root.document, result)
  end
end
