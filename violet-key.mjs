import { createHash } from 'node:crypto'
import { getStore } from '@netlify/blobs'

const durations = new Set([7, 30, 90, 180])
const day = 86400
const respond = (body, status = 200) =>
    Response.json(body, { status, headers: { 'Cache-Control': 'no-store' } })

export default async (request) => {
    if (request.method !== 'POST') return respond({ error: 'method' }, 405)
    if (Number(request.headers.get('content-length')) > 256) return respond({ error: 'invalid' }, 400)
    let key
    try {
        const body = await request.text()
        if (body.length > 256) return respond({ error: 'invalid' }, 400)
        key = JSON.parse(body)?.key
    } catch {
        return respond({ error: 'invalid' }, 400)
    }
    if (typeof key !== 'string' || !/^VH-[A-F0-9]{32}$/.test(key))
        return respond({ error: 'invalid' }, 400)
    const id = createHash('sha256').update(key).digest('hex')
    try {
        const store = getStore({ name: 'violet-licenses', consistency: 'strong' })
        let record = await store.get(id, { type: 'json' })
        if (!record) {
            const days = JSON.parse(process.env.VIOLET_LICENSES ?? '{}')[id]
            if (!durations.has(days)) return respond({ error: 'invalid' }, 404)
            const expiresAt = Math.floor(Date.now() / 1000) + days * day
            const write = await store.setJSON(id, { expiresAt }, { onlyIfNew: true })
            record = write.modified ? { expiresAt } : await store.get(id, { type: 'json' })
        }
        if (!Number.isSafeInteger(record?.expiresAt)) return respond({ error: 'unavailable' }, 503)
        if (record.expiresAt <= Math.floor(Date.now() / 1000)) return respond({ error: 'expired' }, 410)
        return respond({ expiresAt: record.expiresAt })
    } catch {
        return respond({ error: 'unavailable' }, 503)
    }
}
