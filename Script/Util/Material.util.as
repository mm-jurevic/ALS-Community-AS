mixin void setBaseColor(UMaterialInstanceDynamic self, FLinearColor color) {
    self.SetVectorParameterValue(n"BaseColor", color);
}

mixin void setBaseColor(TArray<UMaterialInstanceDynamic> self, FLinearColor color) {
    for (auto item : self) {
        item.setBaseColor(color);
    }
}