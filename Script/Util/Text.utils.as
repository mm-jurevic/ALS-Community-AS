mixin FText toText(FString self) {
    return FText::FromString(self);
}

mixin FText toText(FName self) {
    return FText::FromName(self);
}

namespace TextUtils {
    FText floatToText(float value, int minFracDigits = 1, int maxFracDigits = 1) {
        FNumberFormattingOptions options;
        options.SetMinimumFractionalDigits(minFracDigits);
        options.SetMaximumFractionalDigits(maxFracDigits);

        return FText::AsNumber(value, options);
    }
} // namespace TextUtils
