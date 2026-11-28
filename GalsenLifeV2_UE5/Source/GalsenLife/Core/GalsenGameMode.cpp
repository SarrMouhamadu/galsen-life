#include "Core/GalsenGameMode.h"
#include "Player/GalsenCharacter.h"

AGalsenGameMode::AGalsenGameMode()
{
	DefaultPawnClass = AGalsenCharacter::StaticClass();
}
