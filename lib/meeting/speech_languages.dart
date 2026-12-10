import 'package:flutter/material.dart';
import 'strings.dart';

const speechLanguageCodes = <String>{
  'auto',
  'en',
  'zh',
  'de',
  'es',
  'ru',
  'ko',
  'fr',
  'ja',
  'pt',
  'tr',
  'pl',
  'ca',
  'nl',
  'ar',
  'sv',
  'it',
  'id',
  'hi',
  'fi',
  'vi',
  'he',
  'uk',
  'el',
  'ms',
  'cs',
  'ro',
  'da',
  'hu',
  'ta',
  'no',
  'th',
  'ur',
  'hr',
  'bg',
  'lt',
  'la',
  'mi',
  'ml',
  'cy',
  'sk',
  'te',
  'fa',
  'lv',
  'bn',
  'sr',
  'az',
  'sl',
  'kn',
  'et',
  'mk',
  'br',
  'eu',
  'is',
  'hy',
  'ne',
  'mn',
  'bs',
  'kk',
  'sq',
  'sw',
  'gl',
  'mr',
  'pa',
  'si',
  'km',
  'sn',
  'yo',
  'so',
  'af',
  'oc',
  'ka',
  'be',
  'tg',
  'sd',
  'gu',
  'am',
  'yi',
  'lo',
  'uz',
  'fo',
  'ht',
  'ps',
  'tk',
  'nn',
  'mt',
  'sa',
  'lb',
  'my',
  'bo',
  'tl',
  'mg',
  'as',
  'tt',
  'haw',
  'ln',
  'ha',
  'ba',
  'jw',
  'su',
};
String normalizeSpeechLanguage(String code) =>
    speechLanguageCodes.contains(code) ? code : 'auto';
String speechLanguageName(BuildContext context, String code) {
  final l = meetingLocalization(Localizations.localeOf(context));
  return switch (normalizeSpeechLanguage(code)) {
    'auto' => l.meetingSpeechAuto,
    'en' => l.meetingSpeechEn,
    'zh' => l.meetingSpeechZh,
    'de' => l.meetingSpeechDe,
    'es' => l.meetingSpeechEs,
    'ru' => l.meetingSpeechRu,
    'ko' => l.meetingSpeechKo,
    'fr' => l.meetingSpeechFr,
    'ja' => l.meetingSpeechJa,
    'pt' => l.meetingSpeechPt,
    'tr' => l.meetingSpeechTr,
    'pl' => l.meetingSpeechPl,
    'ca' => l.meetingSpeechCa,
    'nl' => l.meetingSpeechNl,
    'ar' => l.meetingSpeechAr,
    'sv' => l.meetingSpeechSv,
    'it' => l.meetingSpeechIt,
    'id' => l.meetingSpeechId,
    'hi' => l.meetingSpeechHi,
    'fi' => l.meetingSpeechFi,
    'vi' => l.meetingSpeechVi,
    'he' => l.meetingSpeechHe,
    'uk' => l.meetingSpeechUk,
    'el' => l.meetingSpeechEl,
    'ms' => l.meetingSpeechMs,
    'cs' => l.meetingSpeechCs,
    'ro' => l.meetingSpeechRo,
    'da' => l.meetingSpeechDa,
    'hu' => l.meetingSpeechHu,
    'ta' => l.meetingSpeechTa,
    'no' => l.meetingSpeechNo,
    'th' => l.meetingSpeechTh,
    'ur' => l.meetingSpeechUr,
    'hr' => l.meetingSpeechHr,
    'bg' => l.meetingSpeechBg,
    'lt' => l.meetingSpeechLt,
    'la' => l.meetingSpeechLa,
    'mi' => l.meetingSpeechMi,
    'ml' => l.meetingSpeechMl,
    'cy' => l.meetingSpeechCy,
    'sk' => l.meetingSpeechSk,
    'te' => l.meetingSpeechTe,
    'fa' => l.meetingSpeechFa,
    'lv' => l.meetingSpeechLv,
    'bn' => l.meetingSpeechBn,
    'sr' => l.meetingSpeechSr,
    'az' => l.meetingSpeechAz,
    'sl' => l.meetingSpeechSl,
    'kn' => l.meetingSpeechKn,
    'et' => l.meetingSpeechEt,
    'mk' => l.meetingSpeechMk,
    'br' => l.meetingSpeechBr,
    'eu' => l.meetingSpeechEu,
    'is' => l.meetingSpeechIs,
    'hy' => l.meetingSpeechHy,
    'ne' => l.meetingSpeechNe,
    'mn' => l.meetingSpeechMn,
    'bs' => l.meetingSpeechBs,
    'kk' => l.meetingSpeechKk,
    'sq' => l.meetingSpeechSq,
    'sw' => l.meetingSpeechSw,
    'gl' => l.meetingSpeechGl,
    'mr' => l.meetingSpeechMr,
    'pa' => l.meetingSpeechPa,
    'si' => l.meetingSpeechSi,
    'km' => l.meetingSpeechKm,
    'sn' => l.meetingSpeechSn,
    'yo' => l.meetingSpeechYo,
    'so' => l.meetingSpeechSo,
    'af' => l.meetingSpeechAf,
    'oc' => l.meetingSpeechOc,
    'ka' => l.meetingSpeechKa,
    'be' => l.meetingSpeechBe,
    'tg' => l.meetingSpeechTg,
    'sd' => l.meetingSpeechSd,
    'gu' => l.meetingSpeechGu,
    'am' => l.meetingSpeechAm,
    'yi' => l.meetingSpeechYi,
    'lo' => l.meetingSpeechLo,
    'uz' => l.meetingSpeechUz,
    'fo' => l.meetingSpeechFo,
    'ht' => l.meetingSpeechHt,
    'ps' => l.meetingSpeechPs,
    'tk' => l.meetingSpeechTk,
    'nn' => l.meetingSpeechNn,
    'mt' => l.meetingSpeechMt,
    'sa' => l.meetingSpeechSa,
    'lb' => l.meetingSpeechLb,
    'my' => l.meetingSpeechMy,
    'bo' => l.meetingSpeechBo,
    'tl' => l.meetingSpeechTl,
    'mg' => l.meetingSpeechMg,
    'as' => l.meetingSpeechAs,
    'tt' => l.meetingSpeechTt,
    'haw' => l.meetingSpeechHaw,
    'ln' => l.meetingSpeechLn,
    'ha' => l.meetingSpeechHa,
    'ba' => l.meetingSpeechBa,
    'jw' => l.meetingSpeechJw,
    'su' => l.meetingSpeechSu,
    _ => l.meetingSpeechAuto,
  };
}

Future<String?> chooseSpeechLanguage(BuildContext context, String selected) =>
    showDialog<String>(
      context: context,
      builder: (dialogContext) => _SpeechPicker(selected: selected),
    );

class _SpeechPicker extends StatefulWidget {
  const _SpeechPicker({required this.selected});
  final String selected;
  @override
  State<_SpeechPicker> createState() => _SpeechPickerState();
}

class _SpeechPickerState extends State<_SpeechPicker> {
  String _query = '';
  @override
  Widget build(BuildContext context) {
    final sorted = speechLanguageCodes.where((c) => c != 'auto').toList()
      ..sort(
        (a, b) => speechLanguageName(
          context,
          a,
        ).toLowerCase().compareTo(speechLanguageName(context, b).toLowerCase()),
      );
    final filtered = ['auto', ...sorted]
        .where(
          (c) =>
              speechLanguageName(context, c).toLowerCase().contains(_query) ||
              c.toLowerCase().contains(_query),
        )
        .toList();
    return AlertDialog(
      title: Text(tr(context, 'speechChoose')),
      content: SizedBox(
        width: 480,
        height: MediaQuery.sizeOf(context).height * .48,
        child: Column(
          children: [
            Semantics(
              identifier: 'apf-speech-search',
              child: TextField(
                decoration: InputDecoration(
                  prefixIcon: const Icon(Icons.search),
                  labelText: tr(context, 'speechSearch'),
                ),
                onChanged: (v) =>
                    setState(() => _query = v.trim().toLowerCase()),
              ),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: filtered.isEmpty
                  ? Center(child: Text(tr(context, 'speechEmpty')))
                  : ListView.builder(
                      itemCount: filtered.length,
                      itemBuilder: (context, i) {
                        final code = filtered[i];
                        return Semantics(
                          identifier: 'apf-speech-option-${code}',
                          child: ListTile(
                            title: Text(speechLanguageName(context, code)),
                            selected: code == widget.selected,
                            trailing: code == widget.selected
                                ? const Icon(Icons.check)
                                : null,
                            onTap: () => Navigator.pop(context, code),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(tr(context, 'cancel')),
        ),
      ],
    );
  }
}
