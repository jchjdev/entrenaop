const assert = require('node:assert/strict');
const { test } = require('node:test');

require('../website/next/tgcf-engine.js');

function calculate(age, column, objective = '', marks = {}) {
  return JSON.parse(globalThis.entrenaopTgcf(age, column, JSON.stringify({
    upper_body_push_ups_2_min: '',
    abdominal_plank: '',
    run_2000_m: '',
    agility_speed_circuit: '',
    ...marks,
  }), objective));
}

test('rellena mínimos y objetivos de Aire según edad y columna', () => {
  const minima = calculate(25, 'men', 'minimum');
  assert.equal(minima.tests.upper_body_push_ups_2_min.target, '14');
  assert.equal(minima.tests.run_2000_m.target, '11:46');
  assert.deepEqual(Object.values(minima.tests).map(({ points }) => points), [20, 20, 20, 20]);

  const levelB = calculate(25, 'women', 'b');
  assert.equal(Object.values(levelB.tests).reduce((total, { points }) => total + points, 0), 312);

  const age45 = calculate(45, 'men', 'a');
  assert.equal(age45.airUndefinedAge, true);
  assert.equal(age45.airUnavailable, true);
  assert.equal(age45.tests.agility_speed_circuit, undefined);
  assert.equal(Object.keys(age45.tests).length, 3);
});

test('acepta los formatos del teclado móvil y descarta las centésimas de agilidad', () => {
  const { tests } = calculate(25, 'men', '', {
    abdominal_plank: '040',
    run_2000_m: '1146',
    agility_speed_circuit: '15,27',
  });
  assert.equal(tests.abdominal_plank.points, 20);
  assert.equal(tests.run_2000_m.points, 20);
  assert.equal(tests.agility_speed_circuit.points, 20);
  assert.equal(calculate(25, 'men', '', { run_2000_m: '11:72' }).tests.run_2000_m.invalid, true);
});

test('una fila exacta puede puntuar cero y un intervalo contradictorio es indeterminado', () => {
  const score = (mark) => calculate(60, 'women', '', { run_2000_m: mark }).tests.run_2000_m;
  assert.equal(score('1602').points, 0);
  assert.equal(score('1610').entered, true);
  assert.equal(score('1610').points, null);
});
