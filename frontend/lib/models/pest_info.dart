
import 'package:sugar_ai/l10n/app_localizations.dart';

class PestInfo {
  final String key;
  final String imagePath;
  
  PestInfo({
    required this.key,
    required this.imagePath,
  });

  String getLocalizedName(AppLocalizations loc) {
    switch (key) {
      case 'InternodeBorer': return loc.pestName_InternodeBorer;
      case 'MealyBug': return loc.pestName_MealyBug;
      case 'Pyrilla': return loc.pestName_Pyrilla;
      case 'RootBorer': return loc.pestName_RootBorer;
      case 'StemBorer': return loc.pestName_StemBorer;
      case 'Termites': return loc.pestName_Termites;
      case 'TopBorer': return loc.pestName_TopBorer;
      case 'WhiteGrub': return loc.pestName_WhiteGrub;
      case 'WoollyAphid': return loc.pestName_WoollyAphid;
      default: return key;
    }
  }

  String getLocalizedOccur(AppLocalizations loc) {
    switch (key) {
      case 'InternodeBorer': return loc.pestOccur_InternodeBorer;
      case 'MealyBug': return loc.pestOccur_MealyBug;
      case 'Pyrilla': return loc.pestOccur_Pyrilla;
      case 'RootBorer': return loc.pestOccur_RootBorer;
      case 'StemBorer': return loc.pestOccur_StemBorer;
      case 'Termites': return loc.pestOccur_Termites;
      case 'TopBorer': return loc.pestOccur_TopBorer;
      case 'WhiteGrub': return loc.pestOccur_WhiteGrub;
      case 'WoollyAphid': return loc.pestOccur_WoollyAphid;
      default: return "";
    }
  }

  String getLocalizedTreatment(AppLocalizations loc) {
    switch (key) {
      case 'InternodeBorer': return loc.pestTreatment_InternodeBorer;
      case 'MealyBug': return loc.pestTreatment_MealyBug;
      case 'Pyrilla': return loc.pestTreatment_Pyrilla;
      case 'RootBorer': return loc.pestTreatment_RootBorer;
      case 'StemBorer': return loc.pestTreatment_StemBorer;
      case 'Termites': return loc.pestTreatment_Termites;
      case 'TopBorer': return loc.pestTreatment_TopBorer;
      case 'WhiteGrub': return loc.pestTreatment_WhiteGrub;
      case 'WoollyAphid': return loc.pestTreatment_WoollyAphid;
      default: return "";
    }
  }

  String getLocalizedAvoid(AppLocalizations loc) {
    switch (key) {
      case 'InternodeBorer': return loc.pestAvoid_InternodeBorer;
      case 'MealyBug': return loc.pestAvoid_MealyBug;
      case 'Pyrilla': return loc.pestAvoid_Pyrilla;
      case 'RootBorer': return loc.pestAvoid_RootBorer;
      case 'StemBorer': return loc.pestAvoid_StemBorer;
      case 'Termites': return loc.pestAvoid_Termites;
      case 'TopBorer': return loc.pestAvoid_TopBorer;
      case 'WhiteGrub': return loc.pestAvoid_WhiteGrub;
      case 'WoollyAphid': return loc.pestAvoid_WoollyAphid;
      default: return "";
    }
  }
}

List<PestInfo> availablePests = [
  PestInfo(key: 'InternodeBorer', imagePath: 'assets/images/pests/Internode Borer.png'),
  PestInfo(key: 'MealyBug', imagePath: 'assets/images/pests/Mealy Bug and Scale Insect.png'),
  PestInfo(key: 'Pyrilla', imagePath: 'assets/images/pests/Pyrilla.png'),
  PestInfo(key: 'RootBorer', imagePath: 'assets/images/pests/root borer.png'),
  PestInfo(key: 'StemBorer', imagePath: 'assets/images/pests/Stem Borer.png'),
  PestInfo(key: 'Termites', imagePath: 'assets/images/pests/Termites.png'),
  PestInfo(key: 'TopBorer', imagePath: 'assets/images/pests/Top Borer.png'),
  PestInfo(key: 'WhiteGrub', imagePath: 'assets/images/pests/white grub.png'),
  PestInfo(key: 'WoollyAphid', imagePath: 'assets/images/pests/Woolly Aphid.png'),
];
