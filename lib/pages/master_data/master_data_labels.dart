import 'package:flutter/material.dart';

import '../../generated/localization/app_localizations.dart';
import '../../store/master_data/master_data_store.dart';

/// Localized label of a master-data resource.
String masterDataSectionLabel(
  AppLocalizations l10n,
  MasterDataSection section,
) {
  return switch (section) {
    MasterDataSection.plants => l10n.masterDataPlants,
    MasterDataSection.lines => l10n.masterDataLines,
    MasterDataSection.partTypes => l10n.masterDataPartTypes,
    MasterDataSection.teams => l10n.masterDataTeams,
    MasterDataSection.samples => l10n.masterDataSamples,
  };
}

/// Icon that represents a master-data resource.
IconData masterDataSectionIcon(MasterDataSection section) {
  return switch (section) {
    MasterDataSection.plants => Icons.factory_outlined,
    MasterDataSection.lines => Icons.timeline_rounded,
    MasterDataSection.partTypes => Icons.category_outlined,
    MasterDataSection.teams => Icons.groups_outlined,
    MasterDataSection.samples => Icons.inventory_2_outlined,
  };
}

/// Localized "add" action for a resource.
String masterDataAddLabel(AppLocalizations l10n, MasterDataSection section) {
  return switch (section) {
    MasterDataSection.plants => l10n.masterDataAddPlant,
    MasterDataSection.lines => l10n.masterDataAddLine,
    MasterDataSection.partTypes => l10n.masterDataAddPartType,
    MasterDataSection.teams => l10n.masterDataAddTeam,
    MasterDataSection.samples => l10n.masterDataAddSample,
  };
}

/// Localized "edit" title for a resource.
String masterDataEditLabel(AppLocalizations l10n, MasterDataSection section) {
  return switch (section) {
    MasterDataSection.plants => l10n.masterDataEditPlant,
    MasterDataSection.lines => l10n.masterDataEditLine,
    MasterDataSection.partTypes => l10n.masterDataEditPartType,
    MasterDataSection.teams => l10n.masterDataEditTeam,
    MasterDataSection.samples => l10n.masterDataEditSample,
  };
}
