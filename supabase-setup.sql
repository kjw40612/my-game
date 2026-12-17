-- =========================================================
-- 프리마 아키에스 온라인 랭킹 — Supabase SQL Editor에 통째로 붙여 넣고 Run
-- 표 만들기 + RLS 켜기 + 읽기·등록만 허용 (수정·삭제는 정책을 만들지 않아서 차단)
-- =========================================================

-- 1) 점수 표. 등록 시각(created_at)은 서버가 now()로 정한다 (브라우저는 보내지 않는다)
create table if not exists public.scores (
  id         bigint generated always as identity primary key,
  created_at timestamptz not null default now(),
  name       text not null,
  score      integer not null,
  -- 표 자체에도 제한을 건다: 정책이 실수로 바뀌어도 이상한 값은 들어오지 못한다
  constraint score_range check (score >= 0 and score <= 1000000),
  constraint name_length check (char_length(name) between 1 and 8)
);

-- 2) RLS(행 수준 보안) 켜기. 켜는 순간 "정책이 없는 동작"은 전부 막힌다
alter table public.scores enable row level security;

-- 3) 읽기 허용: 누구나(anon) 랭킹을 볼 수 있다
create policy "랭킹 읽기 허용" on public.scores
  for select to anon
  using (true);

-- 4) 등록 허용: 누구나(anon) 점수를 올릴 수 있다. 단 점수 0~100만, 닉네임 1~8자만
create policy "점수 등록 허용" on public.scores
  for insert to anon
  with check (score >= 0 and score <= 1000000 and char_length(name) between 1 and 8);

-- 5) 수정(UPDATE)·삭제(DELETE) 정책은 만들지 않는다 → 아무도 못 한다
--    잘못 들어온 기록은 대시보드(Table Editor)에서 직접 지운다

-- 6) 등록 때 브라우저가 created_at이나 id를 보내지 못하게 열 단위 권한도 좁힌다
revoke insert, select, update, delete on public.scores from anon;
grant insert (name, score) on public.scores to anon;
grant select (name, score, created_at) on public.scores to anon;
