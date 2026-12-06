import 'dart:js_interop';

import 'tm_prediction.dart';

extension type _JsPrediction._(JSObject _) implements JSObject {
  external String get className;
  external double get probability;
  external double get secondProbability;
  external String get summary;
}

@JS('lumaClassify')
external JSPromise<_JsPrediction> _lumaClassify(
  JSString modelUrl,
  JSString dataUrl,
);

Future<TmPrediction> classifyImage(String modelUrl, String dataUrl) async {
  final p = await _lumaClassify(modelUrl.toJS, dataUrl.toJS).toDart;
  return TmPrediction(
    label: p.className,
    probability: p.probability,
    secondProbability: p.secondProbability,
    summary: p.summary,
  );
}
