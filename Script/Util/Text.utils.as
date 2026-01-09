mixin FText ToText(FString Self) { return FText::FromString(Self); }
mixin FText ToText(FName Self) { return FText::FromName(Self); }
mixin FName ToName(FString Self) { return FName(Self); }