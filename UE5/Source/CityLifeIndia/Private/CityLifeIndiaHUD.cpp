#include "CityLifeIndiaHUD.h"

#include "CityLifeIndiaPlayerState.h"
#include "CityLifeIndiaCharacter.h"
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

    Canvas->DrawText(
        GEngine->GetSmallFont(),
        FString::Printf(TEXT("WANTED: %d / 5"), CityPlayerState->GetWantedLevel()),
        Left,
        Top + 82.0f);

    if (const ACityLifeIndiaCharacter* Character = Cast<ACityLifeIndiaCharacter>(PlayerOwner->GetPawn()))
    {
        Canvas->DrawText(
            GEngine->GetSmallFont(),
            FString::Printf(TEXT("STAMINA: %.0f / %.0f"), Character->GetCurrentStamina(), Character->GetMaximumStamina()),
            Left,
            Top + 106.0f);
    }

    Canvas->DrawText(GEngine->GetSmallFont(), TEXT("CURRENT OBJECTIVE"), Left, Top + 144.0f);
    Canvas->DrawText(GEngine->GetSmallFont(), CityPlayerState->GetMissionObjective(), Left, Top + 168.0f);
}
