import {TrainingError} from '../device_training/prescription.ts';
import type {StrengthPrescription} from '../device_training/strength.ts';

// Las claves de Connect identifican el ejercicio al enviar; FIT usa otro formato.
// No se deduce la variante a partir de un nombre traducido o de un patrón muscular.
type GarminExercise = {category:string;name:string;fitCategory:string;fitName:number};
export const garminStrengthExercises:Readonly<Record<string,GarminExercise>>={
  bench_press_barbell:{category:'BENCH_PRESS',name:'BARBELL_BENCH_PRESS',fitCategory:'benchPress',fitName:1},
  push_up_standard:{category:'PUSH_UP',name:'PUSH_UP',fitCategory:'pushUp',fitName:77},
  pull_up_pronated:{category:'PULL_UP',name:'PULL_UP',fitCategory:'pullUp',fitName:38},
  squat_bodyweight:{category:'SQUAT',name:'AIR_SQUAT',fitCategory:'squat',fitName:100},
  goblet_squat:{category:'SQUAT',name:'GOBLET_SQUAT',fitCategory:'squat',fitName:37},
  back_squat:{category:'SQUAT',name:'BARBELL_BACK_SQUAT',fitCategory:'squat',fitName:6},
  front_squat:{category:'SQUAT',name:'BARBELL_FRONT_SQUAT',fitCategory:'squat',fitName:8},
};
const exerciseCodesByFit = new Map(Object.entries(garminStrengthExercises)
  .map(([code,exercise])=>[`${exercise.fitCategory}:${exercise.fitName}`,code]));
export function garminStrengthExerciseCode(fitCategory:unknown,fitName:unknown):string|null{
  return exerciseCodesByFit.get(`${fitCategory}:${fitName}`)??null;
}
export function garminStrengthFitKey(category:unknown,name:unknown):string{
  const exercise=Object.values(garminStrengthExercises).find(e=>e.category===category&&e.name===name);
  return exercise===undefined?'unknown':`${exercise.fitCategory}:${exercise.fitName}`;
}
export function supportsGarminStrength(p:StrengthPrescription):boolean{
  return p.steps.length<=100&&p.steps.every(s=>s.kind==='rest'||s.exerciseCode===null||Object.hasOwn(garminStrengthExercises,s.exerciseCode));
}
export function garminStrengthWorkout(p:StrengthPrescription){
  if(!supportsGarminStrength(p))throw new TrainingError('unsupported_prescription');
  return {workoutName:p.name,description:p.description||'Sesión de fuerza prescrita en EntrenaOP.',sport:'STRENGTH_TRAINING',
    workoutProvider:'EntrenaOP',workoutSourceId:'EntrenaOP',segments:[{segmentOrder:1,sport:'STRENGTH_TRAINING',steps:p.steps.map((s,i)=>({
      type:'WorkoutStep',stepOrder:i+1,description:s.description,intensity:s.kind==='rest'?'REST':'ACTIVE',
      durationType:s.measure==='reps'?'REPS':'TIME',durationValue:s.value,targetType:'OPEN',
      // Sin equivalencia verificada se omiten los campos del catálogo Garmin.
      // El nombre y la pauta originales permanecen en description, sin sustitución.
      ...(s.kind==='rest'?{}:{...(s.exerciseCode===null?{}:{exerciseCategory:garminStrengthExercises[s.exerciseCode].category,exerciseName:garminStrengthExercises[s.exerciseCode].name}),
        ...(s.loadKg==null?{}:{weightValue:s.loadKg,weightDisplayUnit:'KILOGRAM'})}),
    }))}]};
}
