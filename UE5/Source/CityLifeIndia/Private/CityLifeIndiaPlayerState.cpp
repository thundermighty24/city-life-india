#include "CityLifeIndiaPlayerState.h"

ACityLifeIndiaPlayerState::ACityLifeIndiaPlayerState()
{
    SetScore(0.0f);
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

int32 ACityLifeIndiaPlayerState::GetCashBalance() const
{
    return CashBalance;
}

const FString& ACityLifeIndiaPlayerState::GetMissionObjective() const
{
    return MissionObjective;
}
