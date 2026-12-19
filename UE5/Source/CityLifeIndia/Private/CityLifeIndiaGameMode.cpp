#include "CityLifeIndiaGameMode.h"
#include "CityLifeIndiaCharacter.h"
#include "CityLifeIndiaHUD.h"
#include "CityLifeIndiaPlayerController.h"
#include "CityLifeIndiaPlayerState.h"
#include "CityLifeIndiaWorldBuilder.h"
#include "Engine/World.h"

ACityLifeIndiaGameMode::ACityLifeIndiaGameMode()
{
    DefaultPawnClass = ACityLifeIndiaCharacter::StaticClass();
    PlayerControllerClass = ACityLifeIndiaPlayerController::StaticClass();
    PlayerStateClass = ACityLifeIndiaPlayerState::StaticClass();
    HUDClass = ACityLifeIndiaHUD::StaticClass();
}

void ACityLifeIndiaGameMode::BeginPlay()
{
    Super::BeginPlay();
    if (UWorld* World = GetWorld())
    {
        FActorSpawnParameters SpawnParameters;
        SpawnParameters.SpawnCollisionHandlingOverride = ESpawnActorCollisionHandlingMethod::AlwaysSpawn;
        World->SpawnActor<ACityLifeIndiaWorldBuilder>(ACityLifeIndiaWorldBuilder::StaticClass(), FVector::ZeroVector, FRotator::ZeroRotator, SpawnParameters);
    }
}
