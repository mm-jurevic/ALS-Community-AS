namespace OverlayState {
    enum EOverlayState {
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
    TArray<EOverlayState> Entries() { return Helper.Entries(); }
    const FText LocalizedName(EOverlayState EnumEntry) { return Helper.LocalizedName(EnumEntry); }
    const FString NameStr(const EOverlayState EnumEntry) { return Helper.NameStr(EnumEntry); }
    const FText GetDisplayNameTextByValue(int Value) { return Helper.GetDisplayNameTextByValue(Value); }
    const FText GetDisplayNameTextByIndex(int Value) { return Helper.GetDisplayNameTextByIndex(Value); }

    struct OverlayStateEnumHelper {

        private UEnum EnumClass = Cast<UEnum>(FindObject("/Script/Angelscript.EOverlayState"));
        private TArray<EOverlayState> EntriesList = MakeEntries();

        int Num() const {
            // NumEnums() - 1 in order to not generate an entry for EState_Max
            return EnumClass.NumEnums() - 1;
        }

        TArray<EOverlayState> Entries() const { return EntriesList; }
        const FText LocalizedName(const EOverlayState EnumEntry) const { return GetDisplayNameTextByIndex(EnumClass.GetIndexByNameString(NameStr(EnumEntry))); }
        const FString NameStr(const EOverlayState EnumEntry) const { return f"{EnumEntry :n}"; }
        const FText GetDisplayNameTextByValue(int Value) const { return EnumClass.GetDisplayNameTextByValue(Value); }
        const FText GetDisplayNameTextByIndex(int Index) const { return EnumClass.GetDisplayNameTextByIndex(Index); }

        private TArray<EOverlayState> MakeEntries() const {
            TArray<EOverlayState> Result;
            for (uint8 i = 0; i < uint8(Num()); i++) {
                Result.Add(EOverlayState(i));
            }

            return Result;
        }
    }
} // namespace OverlayState
