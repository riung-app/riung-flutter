import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:riung_flutter/src/markdown.dart';

void main() {
  test('escapes of the Riung editor are not shown', () {
    expect(markdownToPlain(r'Hari guru nasional\.'), 'Hari guru nasional.');
    expect(markdownToPlain(r'1\. Satu \* dua \_ tiga'), '1. Satu * dua _ tiga');
  });

  test('marks are dropped and the words stay', () {
    expect(
      markdownToPlain(
        '# Judul\n\nIni **tebal**, *miring* dan `kode`.\n'
        '- satu\n* dua\n> kutipan\n\n---\n'
        '[tautan](https://example.com) ![gambar](https://example.com/a.png)',
      ),
      'Judul\n\nIni tebal, miring dan kode.\n'
      '• satu\n• dua\nkutipan\n\n'
      'tautan gambar',
    );
    expect(
      markdownToPlain('nama_berkas_ini dan 2 * 3'),
      'nama_berkas_ini dan 2  3',
    );
  });

  test('bold and italic become styles', () {
    final spans = markdownSpans('biasa **tebal** _miring_').cast<TextSpan>();
    expect(spans.map((s) => s.text), ['biasa ', 'tebal', ' ', 'miring']);
    expect(spans[1].style?.fontWeight, FontWeight.bold);
    expect(spans[3].style?.fontStyle, FontStyle.italic);
    expect(spans[0].style?.fontWeight, isNull);
  });
}
