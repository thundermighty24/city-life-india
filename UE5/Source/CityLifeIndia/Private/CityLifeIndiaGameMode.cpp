#include "CityLifeIndiaGameMode.h"
#include "CityLifeIndiaCharacter.h"

ACityLifeIndiaGameMode::ACityLifeIndiaGameMode()
{
    DefaultPawnClass = ACityLifeIndiaCharacter::StaticClass();
}
