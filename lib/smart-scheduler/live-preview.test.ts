import { expect,it } from 'vitest';
import fixture from '../../docs/fixtures/smart-calendar-v01-sample.json';
import { liveCalendarPreview,type CalendarRead } from './live-preview';
const source=():CalendarRead=>({user_id:fixture.snapshot.user_id,captured_at:'2026-11-02T08:00:00Z',timezone:'America/Toronto',revision:'0',version_id:null,undo_receipt_id:null,has_active_focus:false,
  schedules:[{...fixture.snapshot.schedules[0],priority:'high',title:'Plan'}],accepted_ids:[],locked_ids:[],accepted_blocks:[],accepted_version_ids:[]});
const window={date:'2026-11-02',days:1,start:'09:00',end:'17:00'};
it('bounds reads, rejects active focus, ownership mismatch and invalid horizons',()=>{
  const read=source();
  expect(()=>liveCalendarPreview(read,'other',window)).toThrow(/unavailable for your account/);
  expect(()=>liveCalendarPreview({...read,has_active_focus:true},read.user_id,window)).toThrow(/focus/);
  expect(()=>liveCalendarPreview({...read,schedules:Array(501).fill(read.schedules[0])},read.user_id,window)).toThrow(/500/);
  expect(()=>liveCalendarPreview(read,read.user_id,{...window,days:15})).toThrow(/1–14/);
  expect(()=>liveCalendarPreview(read,read.user_id,{...window,start:'18:00'})).toThrow(/work window/);
});
it('rejects DST gaps and consistently chooses the later repeated work-window start',()=>{
  const read=source();read.schedules=[];
  expect(()=>liveCalendarPreview(read,read.user_id,{date:'2027-03-14',days:1,start:'02:30',end:'04:00'})).toThrow(/does not exist/);
  expect(liveCalendarPreview(read,read.user_id,{date:'2026-11-01',days:1,start:'01:30',end:'04:00'}).availability[0].start_at).toBe('2026-11-01T06:30:00.000Z');
});
it('excludes a locked inbox task and preserves a manually timed task as fixed',()=>{
  const read=source();read.locked_ids=[read.schedules[0].id];
  expect(liveCalendarPreview(read,read.user_id,window).output.placements).toEqual([]);
  read.locked_ids=[];read.schedules[0].scheduled_date=window.date;read.schedules[0].scheduled_time='10:00:00';
  expect(liveCalendarPreview(read,read.user_id,window).output.placements).toEqual([]);
});

it('keeps per-task receipt provenance separate from the global latest mutation token',()=>{
  const read=source();
  const first={...read.schedules[0],id:'00000000-0000-4000-8000-000000000101',
    scheduled_date:window.date,scheduled_time:'10:00:00',estimated_minutes:30};
  const second={...read.schedules[0],id:'00000000-0000-4000-8000-000000000102',
    scheduled_date:window.date,scheduled_time:'12:00:00',estimated_minutes:30};
  read.schedules=[first,second];
  read.version_id='10000000-0000-4000-8000-000000000099';
  read.accepted_ids=[first.id,second.id];
  read.accepted_blocks=[
    {schedule_id:first.id,version_id:'10000000-0000-4000-8000-000000000011',expected_updated_at:first.updated_at},
    {schedule_id:second.id,version_id:'10000000-0000-4000-8000-000000000022',expected_updated_at:second.updated_at},
  ];
  read.accepted_version_ids=['10000000-0000-4000-8000-000000000011','10000000-0000-4000-8000-000000000022'];
  const preview=liveCalendarPreview(read,read.user_id,window);
  expect(preview.output.base_version_id).toBe(read.version_id);
  expect(preview.output.placements.map(p=>p.schedule_id)).toEqual(expect.arrayContaining([first.id,second.id]));
});
it('feeds privacy-minimized completed-task aggregates into live personalization',()=>{
  const read=source();read.schedules[0].estimated_minutes=null;
  read.historical_samples=[5,6,7].map(n=>({
    user_id:read.user_id,schedule_id:`00000000-0000-4000-8000-${String(n).padStart(12,'0')}`,
    minutes:45,project_id:null,skill_id:null,ended_at:'2026-11-01T18:00:00Z',
  }));
  const preview=liveCalendarPreview(read,read.user_id,window);
  expect(preview.output.placements.find(p=>p.schedule_id===read.schedules[0].id)?.estimate_source).toBe('history_global');
});
it('distinguishes active focus conflicts from input and ownership failures',()=>{
  const read=source();
  const check=(input:CalendarRead,expected:string)=>{
    try{liveCalendarPreview(input,read.user_id,window);throw new Error('Expected preview rejection');}
    catch(error){expect(error).toHaveProperty('code',expected);}
  };
  check({...read,has_active_focus:true},'conflict');
  check({...read,user_id:'other'},'unavailable');
  check({...read,schedules:Array(501).fill(read.schedules[0])},'invalid');
});
