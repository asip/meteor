#!bin ruby
# -* coding: UTF-8 -*-
# frozen_string_literal: true

# require 'rubygems'
require 'meteor'

Meteor::Elements.add(:html, 'ml/sample_html.html')
root = Meteor::Elements.get('/ml/sample_html')

start_time = Time.now.to_f

elm_hello = root.element(id: 'hello')
# elm_hello.attr(class: 'red')
elm_hello['class'] = 'red'
# elm_hello['class'] = nil  # elm_hello.remove_attr('class')

elm_hello2 = root.element(id: 'hello2')
# elm_hello2.content('Hello,Tester')
elm_hello2.content = 'Hello,Tester'

elm_text1 = root.element(id: 'text1')
# elm_text1.attr(value: めも')
elm_text1['value'] = 'めも'
# elm_text1.attr(disabled: true)
elm_text1['disabled'] = true
# elm_text1.attr(required: true)
elm_text1['required'] = true

# elm_text1['disabled'] = nil  # elm_text1.remove_attr('disabled')
# map = elm_text1.attr_map
# map.names.each { |item|
#   puts item
#   puts map.fetch(item)
# }

# elm_radio1 = root.element('input', id: 'radio1', type: 'radio')
# elm_radio1['checked'] = true  # elm_radio1.attr(checked: true)
# puts elm_radio1.document

# elm_select1 = root.element('select', id: 'select1')
# elm_select1 = root.element('select')
# elm_select1['multiple'] = true  # elm_select1.attr(multiple: true)
# puts elm_select1['multiple']    # puts elm_select1.attr('multiple')

# elm_select1.unsafe_content = "<option id=\"option1-2\">オプション1-2</option>"

# elm_option1 = root.element('option', id: 'option1')
# elm_option1['selected'] = true  # elm_option1.attr(selected: true)
# elm_option1['selected'] = nil   # elm_option1.remove_attr('selected')
# puts elm_option1['selected']    # puts elm_option1.attr('selected')
# puts elm_text1['readonly']      # puts elm_text1.attr('readonly')

elm_select2 = root.element('select', id: 'select2')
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

elm_tr1 = root.element('tr', id: 'loop')
elm_ = root.element(elm_tr1)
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

# elms = root.elements(id: 'sample')
# # elms = root.css('div')
# # elms = root.css('div[class=test]')
#
# elms.each_with_index do |elm_, i|
#   elm_['style'] = i.to_s
# end

root.flash

end_time = Time.now.to_f

puts(root.document)

elms = root.elements('tr', id: 'loop')
# elms = root.elements("tr")
# elms = root.elements('input', id: 'radio1', type: 'radio')
# elms = root.css('input[id=radio1][type=radio]')
elms.each do |elm|
  puts('-------')
  puts('doc----')
  puts(elm.document)
  puts('attrs--')
  puts(elm.attributes)
  puts('mixed--')
  puts(elm.mixed_content)
end

puts("charset:#{root.charset}")
puts("content-type:#{root.content_type}")

puts("#{end_time - start_time} sec")
