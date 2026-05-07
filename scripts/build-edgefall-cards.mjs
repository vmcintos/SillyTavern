#!/usr/bin/env node
// Build Edgefall NPC character cards: read characters/edgefall/cards.json,
// embed each card's Tavern V2 JSON into a PNG (chara tEXt chunk) using a
// shared default avatar, write the result to data/default-user/characters/.

import { readFileSync, writeFileSync, mkdirSync, existsSync } from 'node:fs';
import { dirname, join, resolve } from 'node:path';
import { fileURLToPath } from 'node:url';
import extractChunks from 'png-chunks-extract';
import textChunk from 'png-chunk-text';
import encodeChunks from '../src/png/encode.js';

const here = dirname(fileURLToPath(import.meta.url));
const root = resolve(here, '..');
const sourcePath = join(root, 'characters', 'edgefall', 'cards.json');
const avatarPath = join(root, 'default', 'content', 'user-default.png');
const outDir = join(root, 'data', 'default-user', 'characters');

const source = JSON.parse(readFileSync(sourcePath, 'utf8'));
const baseAvatar = readFileSync(avatarPath);
const baseChunks = extractChunks(baseAvatar).filter(c => c.name !== 'tEXt');

mkdirSync(outDir, { recursive: true });

const created = [];
for (const card of source.cards) {
    const tavernCard = {
        spec: 'chara_card_v2',
        spec_version: '2.0',
        data: {
            name: card.name,
            description: card.description,
            personality: card.personality,
            scenario: card.scenario,
            first_mes: card.first_mes,
            mes_example: card.mes_example,
            creator_notes: card.creator_notes,
            system_prompt: card.system_prompt,
            post_history_instructions: card.post_history_instructions,
            alternate_greetings: card.alternate_greetings ?? [],
            tags: card.tags ?? [],
            creator: card.creator,
            character_version: card.character_version,
            extensions: {
                edgefall: {
                    id: card.id,
                    source: source._meta.source,
                    voice_rules: source._meta.voice_rules,
                    world_primer: source.world_primer,
                },
            },
        },
    };

    const charaJson = JSON.stringify(tavernCard);
    const charaB64 = Buffer.from(charaJson, 'utf8').toString('base64');
    const charaChunk = textChunk.encode('chara', charaB64);
    const chunks = [...baseChunks];
    chunks.splice(chunks.length - 1, 0, charaChunk); // insert before IEND
    const png = encodeChunks(chunks);

    const outName = `${card.name}.png`;
    const outPath = join(outDir, outName);
    writeFileSync(outPath, Buffer.from(png));
    created.push(outName);
}

console.log(`Wrote ${created.length} character cards to ${outDir}`);
for (const n of created) console.log(`  ${n}`);
