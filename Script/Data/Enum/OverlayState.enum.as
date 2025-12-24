namespace OverlayState {
    enum E {
        Default,
        Masculine,
        Feminine,
        Injured,
        HandsTied,
        Rifle,
        PistolOneHanded,
        PistolTwoHanded,
        Bow,
        Torch,
        Binoculars,
        Box,
        Barrel
    }

    const OverlayStateEnumHelper Helper = OverlayStateEnumHelper();

    int Num() { return Helper.Num(); }
    TArray<E> Entries() { return Helper.Entries(); }
    const FText LocalizedName(E enumEntry) { return Helper.LocalizedName(enumEntry); }
    const FString NameStr(const E enumEntry) { return Helper.NameStr(enumEntry); }
    const FText GetDisplayNameTextByValue(int value) { return Helper.GetDisplayNameTextByValue(value); }
    const FText GetDisplayNameTextByIndex(int value) { return Helper.GetDisplayNameTextByIndex(value); }

    struct OverlayStateEnumHelper {

        private UEnum EnumClass = Cast<UEnum>(FindObject("/Script/Angelscript.EOverlayState"));
        private TArray<E> EntriesList = MakeEntries();

        int Num() const {
            // NumEnums() - 1 in order to not generate an entry for EState_Max
            return EnumClass.NumEnums() - 1;
        }

        TArray<E> Entries() const { return EntriesList; }
        const FText LocalizedName(const E enumEntry) const { return GetDisplayNameTextByIndex(EnumClass.GetIndexByNameString(NameStr(enumEntry))); }
        const FString NameStr(const E enumEntry) const { return f"{enumEntry :n}"; }
        const FText GetDisplayNameTextByValue(int value) const { return EnumClass.GetDisplayNameTextByValue(value); }
        const FText GetDisplayNameTextByIndex(int index) const { return EnumClass.GetDisplayNameTextByIndex(index); }

        private TArray<E> MakeEntries() const {
            TArray<E> result;
            for (uint8 i = 0; i < uint8(Num()); i++) {
                result.Add(E(i));
            }

            return result;
        }
    }
} // namespace OverlayState
