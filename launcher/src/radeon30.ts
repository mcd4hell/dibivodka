import type { Values } from './types'

// Keep a manually selected lower texture level, even on larger cards.
export function radeon30(vramBytes: number | null, currentTexture: string): Values {
  const lean = currentTexture === '2 levels down' ||
    (vramBytes != null && vramBytes > 0 && vramBytes < 7 * 2 ** 30)
  return {
    upscaler: 'fsr',
    upscaler_mode: 'balanced',
    frame_rate: '30',
    frame_generation: 'off',
    frame_generator: 'fsr',
    ray_reconstruction: 'off',
    texture_detail: lean ? '2 levels down' : '1 level down',
  }
}
