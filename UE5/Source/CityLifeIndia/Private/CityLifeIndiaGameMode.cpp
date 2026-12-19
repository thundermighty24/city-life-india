#include "CityLifeIndiaGameMode.h"
#include "CityLifeIndiaCharacter.h"
#include "CityLifeIndiaWorldBuilder.h"
#include "Engine/World.h"

ACityLifeIndiaGameMode::ACityLifeIndiaGameMode()
{
    DefaultPawnClass = ACityLifeIndiaCharacter::StaticClass();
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
