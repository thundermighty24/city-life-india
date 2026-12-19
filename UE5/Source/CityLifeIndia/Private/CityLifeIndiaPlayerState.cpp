#include "CityLifeIndiaPlayerState.h"

#include "CityLifeIndiaSaveGame.h"
#include "Kismet/GameplayStatics.h"

const FString ACityLifeIndiaPlayerState::SaveSlotName = TEXT("CityLifeIndia_Profile");

ACityLifeIndiaPlayerState::ACityLifeIndiaPlayerState()
{
    SetScore(0.0f);
}

void ACityLifeIndiaPlayerState::BeginPlay()
{
    Super::BeginPlay();
    LoadProgress();
}

void ACityLifeIndiaPlayerState::AddCash(int32 Amount)
{
    CashBalance = FMath::Max(0, CashBalance + Amount);
    SetScore(static_cast<float>(CashBalance));
}

void ACityLifeIndiaPlayerState::SetMissionObjective(const FString& NewObjective)
{
    MissionObjective = NewObjective;
}

void ACityLifeIndiaPlayerState::CompleteHarbourMission(int32 Reward)
{
    if (bHarbourMissionComplete)
    {
        return;
    }

    bHarbourMissionComplete = true;
    AddCash(Reward);
    SetMissionObjective(TEXT("Harbour parcel delivered. Next: collect the market supplies."));
    SaveProgress();
}

void ACityLifeIndiaPlayerState::CompleteMarketMission(int32 Reward)
{
    if (bMarketMissionComplete)
    {
        return;
    }

    bMarketMissionComplete = true;
    AddCash(Reward);
    SetMissionObjective(TEXT("All available starter missions completed. Explore the coastal town."));
    SaveProgress();
}

void ACityLifeIndiaPlayerState::SaveProgress()
{
    UCityLifeIndiaSaveGame* SaveObject = Cast<UCityLifeIndiaSaveGame>(
        UGameplayStatics::CreateSaveGameObject(UCityLifeIndiaSaveGame::StaticClass()));

    if (!SaveObject)
    {
        return;
    }

    SaveObject->CashBalance = CashBalance;
    SaveObject->bHarbourMissionComplete = bHarbourMissionComplete;
    SaveObject->bMarketMissionComplete = bMarketMissionComplete;
    SaveObject->MissionObjective = MissionObjective;

    UGameplayStatics::SaveGameToSlot(SaveObject, SaveSlotName, 0);
}

void ACityLifeIndiaPlayerState::LoadProgress()
{
    if (!UGameplayStatics::DoesSaveGameExist(SaveSlotName, 0))
    {
        return;
    }

    USaveGame* LoadedObject = UGameplayStatics::LoadGameFromSlot(SaveSlotName, 0);
    UCityLifeIndiaSaveGame* SaveObject = Cast<UCityLifeIndiaSaveGame>(LoadedObject);
    if (!SaveObject)
    {
        return;
    }

    CashBalance = FMath::Max(0, SaveObject->CashBalance);
    bHarbourMissionComplete = SaveObject->bHarbourMissionComplete;
    bMarketMissionComplete = SaveObject->bMarketMissionComplete;
    MissionObjective = SaveObject->MissionObjective;
    SetScore(static_cast<float>(CashBalance));
    ++ProgressRevision;
}

int32 ACityLifeIndiaPlayerState::GetCashBalance() const
{
    return CashBalance;
}

const FString& ACityLifeIndiaPlayerState::GetMissionObjective() const
{
    return MissionObjective;
}

bool ACityLifeIndiaPlayerState::HasCompletedHarbourMission() const
{
    return bHarbourMissionComplete;
}

bool ACityLifeIndiaPlayerState::HasCompletedMarketMission() const
{
    return bMarketMissionComplete;
}

int32 ACityLifeIndiaPlayerState::GetProgressRevision() const
{
    return ProgressRevision;
}
