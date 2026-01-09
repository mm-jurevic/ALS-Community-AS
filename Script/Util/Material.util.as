mixin void SetBaseColor(UMaterialInstanceDynamic Self, FLinearColor Color) {
    Self.SetVectorParameterValue(n"BaseColor", Color);
}

mixin void SetBaseColor(TArray<UMaterialInstanceDynamic> Self, FLinearColor Color) {
    for (auto It : Self) {
        It.SetBaseColor(Color);
    }
}