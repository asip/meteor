
# Meteor

A lightweight (X)HTML & XML Parser for Ruby

This libarary is lightweight HTML parser.
This can use as XML parser.
This may be false parser.

This libarary doesn't support all of HTML & XML spec.
This supports a range of HTML & XML spec
thought to be the need routinely.

軽量(簡易?)HTMLパーサです。
XMLパーサとしても使用可能です。
パーサもどきかもしれません。

HTML、XMLの仕様の全てをサポートしてはいません、
日常的に必要と思われる範囲をサポートしています。

This doesn't convert the whole into objects but
converts only elements for the operation into objects.
(This library uses regular expression internally but user
don't need to concern yourself with internal logic.)

DOMのように全体をオブジェクトのツリー構造に変換するのではなく、
操作対象の要素のみをオブジェクトに変換します。
(内部では正規表現を使っていますが、ユーザがそれを意識する
必要は全くありません。)

## Install

```shell
  gem install meteor #gem installation
```


```shell
  # archive installation
  gem build meteor.gemspec
  gem install meteor-*.gem
```

## API

http://rubydoc.info/github/asip/meteor/

## Gem

https://rubygems.org/gems/meteor

## Examples

https://github.com/asip/meteor/tree/master/demo

```shell
bundle exec ruby demo/html.rb   # html
bundle exec ruby demo/xhtml.rb  # xhtml
bundle exec ruby demo/html4.rb  # html4
bundle exec ruby demo/xhtml4.rb # xhtml4
bundle exec ruby demo/xml.rb    # xml
```

## Author

 Yasumasa Ashida (<ys.ashida@gmail.com>)

## Copyright

(c) 2008-present, Yasumasa Ashida
