#include "CityLifeIndiaPlayerController.h"

#include "CityLifeIndiaPlayerState.h"
#include "Components/InputComponent.h"
#include "Engine/Engine.h"

void ACityLifeIndiaPlayerController::SetupInputComponent()
{
    Super::SetupInputComponent();

    if (!InputComponent)
    {
        return;
    }

    InputComponent->BindAction(TEXT("SaveProgress"), IE_Pressed, this, &ACityLifeIndiaPlayerController::SaveProgressInput);
    InputComponent->BindAction(TEXT("LoadProgress"), IE_Pressed, this, &ACityLifeIndiaPlayerController::LoadProgressInput);
}

void ACityLifeIndiaPlayerController::SaveProgressInput()
{
    if (ACityLifeIndiaPlayerState* CityPlayerState = Cast<ACityLifeIndiaPlayerState>(PlayerState))
    {
        CityPlayerState->SaveProgress();
        if (GEngine)
        {
            GEngine->AddOnScreenDebugMessage(-1, 3.0f, FColor::Green, TEXT("Progress saved to this PC."));
        }
    }
}

void ACityLifeIndiaPlayerController::LoadProgressInput()
{
    if (ACityLifeIndiaPlayerState* CityPlayerState = Cast<ACityLifeIndiaPlayerState>(PlayerState))
    {
        CityPlayerState->LoadProgress();
        if (GEngine)
        {
            GEngine->AddOnScreenDebugMessage(-1, 3.0f, FColor::Cyan, TEXT("Saved progress loaded."));
        }
    }
}
