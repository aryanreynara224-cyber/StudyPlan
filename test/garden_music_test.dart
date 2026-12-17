import 'package:flutter_test/flutter_test.dart';
import 'package:studyplan/core/services/garden_music_service.dart';

void main() {
  group('GardenMusicMode.fromTime', () {
    test('memilih versi lagu sesuai jam', () {
      GardenMusicMode at(int h) =>
          GardenMusicMode.fromTime(DateTime(2026, 1, 1, h));

      expect(at(5), GardenMusicMode.pagi);
      expect(at(9), GardenMusicMode.pagi);
      expect(at(10), GardenMusicMode.siang);
      expect(at(14), GardenMusicMode.siang);
      expect(at(15), GardenMusicMode.sore);
      expect(at(17), GardenMusicMode.sore);
      expect(at(18), GardenMusicMode.malam);
      expect(at(23), GardenMusicMode.malam);
      expect(at(0), GardenMusicMode.malam);
      expect(at(4), GardenMusicMode.malam);
    });

    test('path aset tiap mode sesuai nama file', () {
      for (final mode in GardenMusicMode.values) {
        expect(mode.assetPath, 'music/kebun_${mode.name}.wav');
      }
    });
  });
}
