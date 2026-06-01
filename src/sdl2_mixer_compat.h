/* Minimal SDL_mixer declarations used when linking Cuyo's SDL 1.2 code
   against SDL2_mixer. Including SDL2_mixer.h directly would mix SDL 1.2
   compatibility headers and SDL2 headers in the same translation unit. */

#ifndef SDL2_MIXER_COMPAT_H
#define SDL2_MIXER_COMPAT_H

#include <SDL.h>

#ifndef MIX_DEFAULT_FREQUENCY
#define MIX_DEFAULT_FREQUENCY 44100
#endif

#ifndef MIX_DEFAULT_FORMAT
#define MIX_DEFAULT_FORMAT AUDIO_S16SYS
#endif

#ifndef MIX_MAX_VOLUME
#define MIX_MAX_VOLUME SDL_MIX_MAXVOLUME
#endif

extern "C" {

typedef struct _Mix_Music Mix_Music;

typedef struct Mix_Chunk {
  int allocated;
  Uint8 *abuf;
  Uint32 alen;
  Uint8 volume;
} Mix_Chunk;

int Mix_OpenAudio(int frequency, Uint16 format, int channels, int chunksize);
void Mix_FreeMusic(Mix_Music *music);
void Mix_FreeChunk(Mix_Chunk *chunk);
Mix_Music *Mix_LoadMUS(const char *file);
Mix_Chunk *Mix_LoadWAV(const char *file);
int Mix_PlayMusic(Mix_Music *music, int loops);
int Mix_PlayChannel(int channel, Mix_Chunk *chunk, int loops);
int Mix_SetPanning(int channel, Uint8 left, Uint8 right);
int Mix_VolumeMusic(int volume);

}

#endif
