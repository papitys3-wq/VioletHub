import { createHash, randomBytes } from 'node:crypto'

const days = Number(process.argv[2])
if (![7, 30, 90, 180].includes(days)) {
    console.error('Usage: node vortex-server/generate-violet-key.mjs <7|30|90|180>')
    process.exit(1)
}
const key = 'VH-' + randomBytes(16).toString('hex').toUpperCase()
const hash = createHash('sha256').update(key).digest('hex')
console.log('Key:', key)
console.log('VIOLET_LICENSES entry:', JSON.stringify({ [hash]: days }))
