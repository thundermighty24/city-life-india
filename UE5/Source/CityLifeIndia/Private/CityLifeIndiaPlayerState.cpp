#include "CityLifeIndiaPlayerState.h"

#include "CityLifeIndiaSaveGame.h"
#include "Kismet/GameplayStatics.h"

const FString ACityLifeIndiaPlayerState::SaveSlotName = TEXT("CityLifeIndia_Profile");

ACityLifeIndiaPlayerState::ACityLifeIndiaPlayerState()
{
    PrimaryActorTick.bCanEverTick = true;
    SetScore(0.0f);
}

void ACityLifeIndiaPlayerState::BeginPlay()
{
    Super::BeginPlay();
    LoadProgress();
}

void ACityLifeIndiaPlayerState::Tick(float DeltaSeconds)
{
    Super::Tick(DeltaSeconds);
    if (WantedLevel <= 0)
    {
        return;
    }

    WantedDecayCountdown -= DeltaSeconds;
    if (WantedDecayCountdown <= 0.0f)
    {
        WantedLevel = FMath::Max(0, WantedLevel - 1);
        WantedDecayCountdown = WantedLevel > 0 ? 30.0f : 0.0f;
    }
}

void ACityLifeIndiaPlayerState::AddCash(int32 Amount)
{
    CashBalance = FMath::Max(0, CashBalance + Amount);
    SetScore(static_cast<float>(CashBalance));
}

ECityLifePurchaseResult ACityLifeIndiaPlayerState::TryPurchaseHealthItem(const FString& ItemName, int32 Cost, int32 HealthRestore)
{
    if (Cost <= 0 || HealthRestore <= 0 || ItemName.IsEmpty())
    {
        return ECityLifePurchaseResult::NotAvailable;
    }

    if (Health >= MaxHealth)
    {
        return ECityLifePurchaseResult::AlreadyAtFullHealth;
    }

    if (CashBalance < Cost)
    {
        return ECityLifePurchaseResult::InsufficientFunds;
    }

    CashBalance -= Cost;
    Health = FMath::Clamp(Health + HealthRestore, 0, MaxHealth);
    SetScore(static_cast<float>(CashBalance));
    SaveProgress();
    return ECityLifePurchaseResult::Purchased;
}

void ACityLifeIndiaPlayerState::ApplyDamage(int32 DamageAmount)
{
    if (DamageAmount <= 0)
    {
        return;
    }

    Health = FMath::Clamp(Health - DamageAmount, 0, MaxHealth);
    SaveProgress();
}

void ACityLifeIndiaPlayerState::RaiseWantedLevel(int32 Amount)
{
    if (Amount <= 0)
    {
        return;
    }

    WantedLevel = FMath::Clamp(WantedLevel + Amount, 0, 5);
    WantedDecayCountdown = 45.0f;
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

void ACityLifeIndiaPlayerState::CompleteCourierMission(int32 Reward)
{
    if (bCourierMissionComplete)
    {
        return;
    }

    bCourierMissionComplete = true;
    AddCash(Reward);
    SetMissionObjective(TEXT("Emergency medical supplies delivered. The courier challenge is complete."));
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
    SaveObject->Health = Health;
    SaveObject->bHarbourMissionComplete = bHarbourMissionComplete;
    SaveObject->bMarketMissionComplete = bMarketMissionComplete;
    SaveObject->bCourierMissionComplete = bCourierMissionComplete;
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
    Health = FMath::Clamp(SaveObject->Health, 0, MaxHealth);
    bHarbourMissionComplete = SaveObject->bHarbourMissionComplete;
    bMarketMissionComplete = SaveObject->bMarketMissionComplete;
    bCourierMissionComplete = SaveObject->bCourierMissionComplete;
    MissionObjective = SaveObject->MissionObjective;
    SetScore(static_cast<float>(CashBalance));
    ++ProgressRevision;
}

int32 ACityLifeIndiaPlayerState::GetCashBalance() const
{
    return CashBalance;
}

int32 ACityLifeIndiaPlayerState::GetHealth() const
{
    return Health;
}

int32 ACityLifeIndiaPlayerState::GetMaxHealth() const
{
    return MaxHealth;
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

bool ACityLifeIndiaPlayerState::HasCompletedCourierMission() const
{
    return bCourierMissionComplete;
}

int32 ACityLifeIndiaPlayerState::GetWantedLevel() const
{
    return WantedLevel;
}

int32 ACityLifeIndiaPlayerState::GetProgressRevision() const
{
    return ProgressRevision;
}
