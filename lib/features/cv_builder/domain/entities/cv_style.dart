/// Which market a CV is written for. Choosing one only sets which personal
/// fields are shown by default (see [defaultFields]); it never deletes data, and
/// every field can still be toggled afterwards.
enum CvStyle {
  international,
  gulf,
  southAsia,
  europe;

  static CvStyle? tryParse(Object? raw) {
    for (final value in values) {
      if (value.name == raw) {
        return value;
      }
    }
    return null;
  }

  /// International stays ATS-safe: no photo, no personal details, no
  /// declaration or signature.
  Set<PersonalField> get defaultFields => switch (this) {
    CvStyle.international => const {},
    CvStyle.gulf => const {
      PersonalField.photo,
      PersonalField.dateOfBirth,
      PersonalField.nationality,
      PersonalField.passport,
      PersonalField.visaStatus,
      PersonalField.drivingLicence,
    },
    CvStyle.southAsia => const {
      PersonalField.photo,
      PersonalField.dateOfBirth,
      PersonalField.nationality,
      PersonalField.maritalStatus,
      PersonalField.declaration,
      PersonalField.signature,
    },
    // Europe keeps personal details to a minimum: all optional, all off.
    CvStyle.europe => const {},
  };

  /// The personal fields this style offers in the builder and may print. A
  /// field outside this set is hidden from the form and never printed, even if
  /// data for it is stored (it is kept, not deleted). Europe leaves out
  /// religion, marital status, date of birth, gender, passport, declaration and
  /// signature on purpose: they are not expected on a European CV.
  Set<PersonalField> get availableFields => switch (this) {
    CvStyle.europe => const {
      PersonalField.photo,
      PersonalField.nationality,
      PersonalField.workPermit,
    },
    _ => {
      for (final field in PersonalField.values)
        if (field != PersonalField.workPermit) field,
    },
  };

  bool allows(PersonalField field) => availableFields.contains(field);

  /// Europe prints no free-form detail rows either, so nothing from another
  /// style's rows (for example a "Father's name" row) can reach the PDF.
  bool get allowsCustomRows => this != CvStyle.europe;
}

enum PaperSize {
  a4,
  letter;

  static PaperSize? tryParse(Object? raw) {
    for (final value in values) {
      if (value.name == raw) {
        return value;
      }
    }
    return null;
  }
}

/// A personal detail (or block) with its own "show on CV" switch.
enum PersonalField {
  photo,
  dateOfBirth,
  nationality,
  passport,
  visaStatus,
  drivingLicence,
  maritalStatus,
  religion,
  gender,
  declaration,
  signature,
  // Europe only: "Work permit: EU Blue Card". Added last: fields are stored by
  // name, so the order does not matter, but keep old ones first.
  workPermit;

  static PersonalField? tryParse(Object? raw) {
    for (final value in values) {
      if (value.name == raw) {
        return value;
      }
    }
    return null;
  }
}
