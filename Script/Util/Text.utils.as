mixin FText toText(FString Self) { return FText::FromString(Self); }
mixin FText toText(FName Self) { return FText::FromName(Self); }
mixin FName toName(FString Self) { return FName(Self); }

namespace TextUtils {
    FText floatToText(float Value, int MinFracDigits = 1, int MaxFracDigits = 1) {
        FNumberFormattingOptions options;
        options.SetMinimumFractionalDigits(MinFracDigits);
        options.SetMaximumFractionalDigits(MaxFracDigits);

        return FText::AsNumber(Value, options);
    }
} // namespace TextUtils
