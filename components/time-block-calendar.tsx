'use client';
import { useActionState, useEffect, useRef, useState, useTransition } from 'react';
import { startSession } from '@/app/dashboard/actions';
import { useRouter } from 'next/navigation';
import { saveTimeBlock, type BlockResult } from '@/app/calendar/block-actions';
import { addDays, type Schedule } from '@/lib/planning';
import { conflictingTasks, dayBlockLayout, timestampLabel } from '@/lib/time-blocks';
import { SubmitButton } from './submit-button';

function BlockEditor({task,tasks,date}:{task:Schedule;tasks:Schedule[];date:string}){
 const [state,action]=useActionState(saveTimeBlock,{});
 const router=useRouter();
 const [expected,setExpected]=useState(task.updated_at??'');
 const [awaitingRefresh,setAwaitingRefresh]=useState(false);
 const dirty=useRef(false),handledSave=useRef<number|undefined>(undefined);
 useEffect(()=>{if(!dirty.current&&!awaitingRefresh)setExpected(task.updated_at??'');},[task.updated_at,awaitingRefresh]);
 useEffect(()=>{if(state.savedAt&&state.savedAt!==handledSave.current){handledSave.current=state.savedAt;dirty.current=false;setAwaitingRefresh(true);router.refresh();}},[state.savedAt,router]);
 useEffect(()=>{if(awaitingRefresh&&task.updated_at!==expected){setExpected(task.updated_at??'');setAwaitingRefresh(false);}},[awaitingRefresh,task.updated_at,expected]);
 return <form action={action} onInput={()=>{dirty.current=true;}} onChange={()=>{dirty.current=true;}} className="mt-3 grid gap-3 rounded border bg-white p-4 sm:grid-cols-2">
  {awaitingRefresh&&<p role="status" className="text-sm sm:col-span-2">Saved. Syncing the latest task revision…</p>}
  <fieldset disabled={awaitingRefresh} className="contents">
  <h3 className="font-semibold sm:col-span-2">Arrange: {task.title}</h3>
  <input type="hidden" name="id" value={task.id}/><input type="hidden" name="expected_updated_at" value={expected}/>
  <input type="hidden" name="series_revisions" value={JSON.stringify(Object.fromEntries(tasks.filter(item=>task.series_id && item.series_id===task.series_id).map(item=>[item.id,item.updated_at])))}/>
  <label className="text-sm">Planned date<input name="date" type="date" defaultValue={task.scheduled_date??date} className="block w-full rounded border p-2"/></label>
  <label className="text-sm">Start time<input name="time" type="time" defaultValue={task.scheduled_time?.slice(0,5)??'14:00'} className="block w-full rounded border p-2"/></label>
  <label className="text-sm">Duration (minutes)<input name="minutes" type="number" min={1} max={1440} defaultValue={task.estimated_minutes??30} className="block w-full rounded border p-2"/></label>
  {task.series_id&&<label className="text-sm">Edit scope<select name="scope" className="block w-full rounded border p-2"><option value="one">Only this occurrence</option><option value="future">This and future unfinished</option></select></label>}
  <p className="text-xs sm:col-span-2">Deadline: {task.deadline??'None'}. Changing this block keeps the deadline. Clear both planned date and time to return to Inbox.</p>
  <SubmitButton label="Save time block"/>
  {state.error&&<p role="alert" className="break-words text-red-800 sm:col-span-2">{state.error}</p>}{state.success&&<p role="status" className="sm:col-span-2">{state.success}</p>}
  </fieldset>
 </form>;
}
export function TimeBlockCalendar({tasks,date,view,zone,executionRecovery=false,initialTask=''}:{initialTask?:string;tasks:Schedule[];date:string;view:'day'|'week';zone:string;executionRecovery?:boolean}){
 const [ready,setReady]=useState(false);
 const [mobileDay,setMobileDay]=useState(date);
 useEffect(()=>setMobileDay(date),[date,view]);
 useEffect(()=>setReady(true),[]);
 const router=useRouter(),[selected,setSelected]=useState(tasks.some(task=>task.id===initialTask&&!task.deleted_at&&!task.is_done)?initialTask:''),[result,setResult]=useState<BlockResult>({}),[pending,startTransition]=useTransition();
 const offset=(new Date(`${date}T12:00:00Z`).getUTCDay()+6)%7;
 const dates=Array.from({length:view==='week'?7:1},(_,i)=>addDays(date,view==='week'?i-offset:0));
 const live=tasks.filter(task=>!task.deleted_at),inbox=live.filter(task=>!task.scheduled_date&&!task.is_done);
 const chosen=live.find(task=>task.id===selected);
 function drop(event:React.DragEvent<HTMLElement>,day:string){
  event.preventDefault();
  try{
   const payload=JSON.parse(event.dataTransfer.getData('application/x-focus-task'));
   const task=live.find(item=>item.id===payload.id);if(!task||task.is_done)return;
   const rect=event.currentTarget.getBoundingClientRect();const minute=Math.min(1425,Math.max(0,Math.round((event.clientY-rect.top)/.8/15)*15));
   const form=new FormData();form.set('id',task.id);form.set('expected_updated_at',task.updated_at??'');
   let start=minute,duration=task.estimated_minutes??30;
   if(payload.kind==='resize'){
    if(task.scheduled_date!==day||!task.scheduled_time)return;
    start=Number(task.scheduled_time.slice(0,2))*60+Number(task.scheduled_time.slice(3,5));duration=Math.max(15,minute-start);
   }
   form.set('date',day);form.set('time',`${String(Math.floor(start/60)).padStart(2,'0')}:${String(start%60).padStart(2,'0')}`);form.set('minutes',String(duration));
   startTransition(async()=>{const saved=await saveTimeBlock({},form);setResult(saved);if(!saved.error)router.refresh();});
  }catch{setResult({error:'Could not move this task. Use the editor below.'});}
 }
 function drag(event:React.DragEvent,id:string,kind='move'){event.dataTransfer.setData('application/x-focus-task',JSON.stringify({id,kind}));event.dataTransfer.effectAllowed='move';}
 return <section data-time-block-ready={ready?"true":"false"} aria-busy={!ready||pending} className="my-6 min-w-0" aria-label={`${view} time blocking`}>
  <p className="mb-3 text-sm">Times follow {zone}. Drag an Inbox task onto the timeline, move a block, or drag its Resize handle. The editor provides the same operations with keyboard or touch. Overlaps are allowed. DST dates show elapsed durations; repeated start times use the later occurrence, matching server reminders.</p>
  {view==='week'&&<label className="mb-3 block text-sm sm:hidden">Week day (mobile)<select aria-label="Week day (mobile)" value={dates.includes(mobileDay)?mobileDay:dates[0]} onChange={event=>setMobileDay(event.target.value)} className="mt-1 block w-full rounded border bg-white p-3">{dates.map(day=><option key={day} value={day}>{day}</option>)}</select></label>}
  <div className="mb-3 flex flex-wrap gap-2"><label className="text-sm">Arrange task<select aria-label="Arrange task" value={selected} onChange={e=>setSelected(e.target.value)} className="ml-2 max-w-full rounded border p-2"><option value="">Choose a task</option>{live.filter(task=>!task.is_done).map(task=><option key={task.id} value={task.id}>{task.title}</option>)}</select></label>
   {inbox.map(task=><button key={task.id} draggable={ready} onDragStart={event=>drag(event,task.id)} onClick={()=>setSelected(task.id)} className="max-w-full break-words rounded border px-3 py-2 text-sm">Inbox: {task.title}</button>)}
  </div>
  {result.error&&<p role="alert" className="my-2 text-red-800">{result.error}</p>}{result.success&&<p role="status" className="my-2">{result.success}</p>}{pending&&<p role="status">Saving block…</p>}
  {executionRecovery&&chosen&&!chosen.is_done&&<form action={startSession} className="my-3"><input type="hidden" name="schedule_id" value={chosen.id}/><input type="hidden" name="skill_id" value={chosen.skill_id??''}/><SubmitButton label="Focus selected task" pendingLabel="Starting…"/></form>}
  {chosen&&<BlockEditor key={chosen.id} task={chosen} tasks={tasks} date={date}/>}
  {view==='week'&&<p className="mb-2 hidden text-xs text-slate-500 sm:block xl:hidden">On narrower desktop screens, scroll horizontally to reach all seven days.</p>}
  <div tabIndex={view==='week'?0:undefined} role={view==='week'?'region':undefined} aria-label={view==='week'?'Seven-day timeline':undefined} onKeyDown={view==='week'?event=>{const target=event.currentTarget;if(event.key==='ArrowRight'){event.preventDefault();target.scrollBy({left:Math.max(80,target.clientWidth*.8)});}else if(event.key==='ArrowLeft'){event.preventDefault();target.scrollBy({left:-Math.max(80,target.clientWidth*.8)});}else if(event.key==='Home'){event.preventDefault();target.scrollTo({left:0});}else if(event.key==='End'){event.preventDefault();target.scrollTo({left:target.scrollWidth});}}:undefined} className="mt-3 overflow-x-auto rounded border bg-white"><div className={view==='week'?'flex min-w-0 sm:min-w-[1120px] xl:min-w-0':'flex min-w-[280px]'}>
   <div className="w-12 shrink-0 pt-9" aria-hidden="true">{Array.from({length:24},(_,h)=><div key={h} className="h-12 text-xs text-slate-500">{String(h).padStart(2,'0')}:00</div>)}</div>
   {dates.map(day=>{
    const layout=dayBlockLayout(live,day,zone);
    return <div key={day} className={`min-w-0 flex-1 border-l ${view==='week'&&mobileDay!==day?'hidden sm:block':''}`}><h3 className="h-9 p-2 text-sm font-semibold">{day}{layout.dst ? " · DST" : ""}</h3>
     <div className="relative h-[1152px]" onDragOver={event=>event.preventDefault()} onDrop={event=>drop(event,day)} aria-label={`Timeline ${day}`}>
      {Array.from({length:24},(_,h)=><div key={h} className="pointer-events-none absolute w-full border-t border-slate-100" style={{top:h*48}}/>)}
      {layout.segments.map(({task,interval,top,height,lane,continued,carries})=>{
       const conflicts=conflictingTasks(task,live,zone),lanes=layout.lanes;
       // A 60-minute block is only 48px tall at this timeline scale. Keep its
       // title and time legible; the title opens the full keyboard/touch editor.
       // The drag-resize affordance is reserved for blocks tall enough to hold it.
       const compact=height*.8<64;
       return <article key={task.id} data-compact={compact?"true":"false"} draggable={ready&&!task.is_done} onDragStart={event=>drag(event,task.id)} className={`absolute overflow-hidden rounded border p-1 text-xs ${task.is_done?'border-slate-300 bg-slate-100':'border-blue-400 bg-blue-50'}`}
        style={{top:top*.8,height:Math.max(32,height*.8),left:`${lane*100/lanes}%`,width:`${100/lanes}%`}}>
        <button onClick={()=>setSelected(task.id)} className="block w-full min-w-0 truncate whitespace-nowrap text-left font-semibold underline">{task.title}</button>
        <p className="truncate whitespace-nowrap">{continued ? "Continued · " : ""}{task.scheduled_time?.slice(0,5)}–{interval?timestampLabel(interval.end,zone):'?'} · {task.estimated_minutes??'?'}m{carries ? " · continues tomorrow" : ""}</p>
        {!compact&&conflicts.length>0&&<p role="status" className="text-amber-900">Overlaps {conflicts.length} task(s)</p>}
        {!compact&&interval?.ambiguous&&<p>Repeated time: standard occurrence</p>}
        {!compact&&!interval&&<p className="text-amber-900">Check time / duration</p>}
        {!compact&&!task.is_done&&<button draggable={ready} onDragStart={event=>{event.stopPropagation();drag(event,task.id,'resize');}} onClick={()=>setSelected(task.id)} aria-label={`Resize ${task.title}`} className="absolute bottom-0 left-0 w-full cursor-ns-resize border-t bg-blue-50 text-left">Resize / edit</button>}
       </article>;
      })}
     </div>
    </div>;
   })}
  </div></div>

 </section>;
}
