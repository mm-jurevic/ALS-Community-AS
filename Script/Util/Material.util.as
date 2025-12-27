mixin void setBaseColor(UMaterialInstanceDynamic Self, FLinearColor Color) {
    Self.SetVectorParameterValue(n"BaseColor", Color);
}

mixin void setBaseColor(TArray<UMaterialInstanceDynamic> Self, FLinearColor Color) {
    for (auto it : Self) {
        it.setBaseColor(Color);
    }
}