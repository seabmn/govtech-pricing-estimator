export type SupportedLocale = 'en-GB' | 'cy-GB' | 'gd-GB';

export const TRANSLATIONS: Record<SupportedLocale, Record<string, string>> = {
  'en-GB': {
    rateCardEditRestriction: "Only Commercial Director can publish a new rate card version.",
    auditHistory: "Audit History",
    noAuditEntries: "No audit entries recorded for this estimate yet.",
    errorLoadingAudit: "Error loading audit entries",
    auditTimestamp: "Timestamp (UTC)",
    auditPersona: "Persona",
    auditAction: "Action",
    auditChangedFields: "Changed Fields",
    dismiss: "Dismiss",
    saving: "Saving…",
    errorTimeout: "The request timed out. Please try again."
  },
  'cy-GB': {
    rateCardEditRestriction: "Dim ond Cyfarwyddwr Masnachol all gyhoeddi fersiwn newydd o'r cerdyn cyfradd.",
    auditHistory: "Hanes Archwilio",
    noAuditEntries: "Dim meini prawf archwilio wedi'u cofnodi ar gyfer yr amcangyfrif hwn eto.",
    errorLoadingAudit: "Gwall wrth lwytho meini prawf archwilio",
    auditTimestamp: "Amserstamp (UTC)",
    auditPersona: "Persona",
    auditAction: "Gweithred",
    auditChangedFields: "Meysydd Newid",
    dismiss: "Cau",
    saving: "Yn arbed…",
    errorTimeout: "Mae’r cais wedi amseru allan. Ceisiwch eto."
  },
  'gd-GB': {
    rateCardEditRestriction: "Is e a-mhàin Stiùiriche Malairteach as urrainn tionndadh cairt reata ùr fhoillseachadh.",
    auditHistory: "Taazair Sgrùdaidh",
    noAuditEntries: "Chan eil clàran sgrùdaidh air an clàradh airson a' mheasgaiche seo fhathast.",
    errorLoadingAudit: "Mearachd a' luchdadh clàran sgrùdaidh",
    auditTimestamp: "Timestamp (UTC)",
    auditPersona: "Persona",
    auditAction: "Gnìomh",
    auditChangedFields: "Raointean air an Atharrachadh",
    dismiss: "Sguab às",
    saving: "A' sàbhaladh…",
    errorTimeout: "Thàinig an t-àm gu crìch airson an iarrtais. Feuch ris a-rithist."
  }
};

