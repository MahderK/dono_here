import 'enums.dart';

/// Red-cell donor → recipient compatibility (who a donor's blood can be given to).
const Map<BloodType, Set<BloodType>> _donatesTo = {
  BloodType.oNegative: {
    BloodType.oNegative,
    BloodType.oPositive,
    BloodType.aNegative,
    BloodType.aPositive,
    BloodType.bNegative,
    BloodType.bPositive,
    BloodType.abNegative,
    BloodType.abPositive,
  },
  BloodType.oPositive: {
    BloodType.oPositive,
    BloodType.aPositive,
    BloodType.bPositive,
    BloodType.abPositive,
  },
  BloodType.aNegative: {
    BloodType.aNegative,
    BloodType.aPositive,
    BloodType.abNegative,
    BloodType.abPositive,
  },
  BloodType.aPositive: {BloodType.aPositive, BloodType.abPositive},
  BloodType.bNegative: {
    BloodType.bNegative,
    BloodType.bPositive,
    BloodType.abNegative,
    BloodType.abPositive,
  },
  BloodType.bPositive: {BloodType.bPositive, BloodType.abPositive},
  BloodType.abNegative: {BloodType.abNegative, BloodType.abPositive},
  BloodType.abPositive: {BloodType.abPositive},
};

/// Whether [donor] blood can be safely given to a recipient needing [recipient].
bool isBloodTypeCompatible({
  required BloodType donor,
  required BloodType recipient,
}) {
  return _donatesTo[donor]?.contains(recipient) ?? false;
}
