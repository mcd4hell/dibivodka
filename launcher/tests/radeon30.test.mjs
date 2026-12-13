import assert from 'node:assert/strict'
import test from 'node:test'
import { radeon30 } from '../src/radeon30.ts'

const gib = 2 ** 30

test('the 8 GiB Radeon profile prioritizes rendered frames and reduces texture detail', () => {
  assert.deepEqual(radeon30(8 * gib, 'default'), {
    upscaler: 'fsr',
    upscaler_mode: 'balanced',
    frame_rate: '30',
    frame_generation: 'off',
    frame_generator: 'fsr',
    ray_reconstruction: 'off',
    texture_detail: '1 level down',
  })
})

test('lower VRAM or a manually selected lower texture level uses the leaner setting', () => {
  assert.equal(radeon30(6 * gib, 'default').texture_detail, '2 levels down')
  assert.equal(radeon30(8 * gib, '2 levels down').texture_detail, '2 levels down')
  assert.equal(radeon30(null, 'default').texture_detail, '1 level down')
})
