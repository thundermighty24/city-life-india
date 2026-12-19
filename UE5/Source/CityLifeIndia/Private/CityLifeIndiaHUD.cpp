#include "CityLifeIndiaHUD.h"

#include "CityLifeIndiaPlayerState.h"
#include "Engine/Canvas.h"
#include "Engine/Engine.h"
#include "GameFramework/PlayerController.h"

void ACityLifeIndiaHUD::DrawHUD()
{
    Super::DrawHUD();

    if (!Canvas || !PlayerOwner || !GEngine)
    {
        return;
    }

    ACityLifeIndiaPlayerState* CityPlayerState = Cast<ACityLifeIndiaPlayerState>(PlayerOwner->PlayerState);
    if (!CityPlayerState)
    {
        return;
    }

    const float Left = 42.0f;
    const float Top = 34.0f;

    Canvas->DrawText(GEngine->GetMediumFont(), TEXT("CITY LIFE INDIA"), Left, Top);
    Canvas->DrawText(
        GEngine->GetSmallFont(),
        FString::Printf(TEXT("CASH: Rs. %d"), CityPlayerState->GetCashBalance()),
        Left,
        Top + 34.0f);

    Canvas->DrawText(
        GEngine->GetSmallFont(),
        FString::Printf(TEXT("HEALTH: %d / %d"), CityPlayerState->GetHealth(), CityPlayerState->GetMaxHealth()),
        Left,
        Top + 58.0f);

    Canvas->DrawText(GEngine->GetSmallFont(), TEXT("CURRENT OBJECTIVE"), Left, Top + 96.0f);
    Canvas->DrawText(GEngine->GetSmallFont(), CityPlayerState->GetMissionObjective(), Left, Top + 120.0f);
}
