#pragma once

#include "CoreMinimal.h"
#include "GameFramework/SaveGame.h"
#include "CityLifeIndiaSaveGame.generated.h"

UCLASS()
class CITYLIFEINDIA_API UCityLifeIndiaSaveGame : public USaveGame
{
    GENERATED_BODY()

public:
    UPROPERTY(SaveGame)
    int32 CashBalance = 0;

    UPROPERTY(SaveGame)
    int32 Health = 100;

    UPROPERTY(SaveGame)
    bool bHarbourMissionComplete = false;

    UPROPERTY(SaveGame)
    bool bMarketMissionComplete = false;

    UPROPERTY(SaveGame)
    bool bCourierMissionComplete = false;

    UPROPERTY(SaveGame)
    FString MissionObjective = TEXT("Find the parcel near the bus stop.");
};
