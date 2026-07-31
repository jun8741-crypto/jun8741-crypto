#!/usr/bin/env bash
# GitHub 프로필 대문 README를 용도별 버전으로 전환한다.
#
#   ./switch-profile.sh rnd    # 정부 R&D 과제 기획·수행 버전
#   ./switch-profile.sh ds     # 데이터 사이언티스트 버전
#   ./switch-profile.sh        # 현재 어느 버전인지 확인만
#
# variants/ 안의 원본을 README.md로 복사할 뿐이라 언제든 되돌릴 수 있다.
# 커밋·푸시는 확인 후 직접 하거나 --push 를 붙인다.

set -euo pipefail
cd "$(dirname "$0")"

VARIANTS=(ds rnd)
LABEL_ds="데이터 사이언티스트"
LABEL_rnd="정부 R&D 과제 기획·수행"

current() {
  for v in "${VARIANTS[@]}"; do
    if [ -f "variants/README.$v.md" ] && diff -q README.md "variants/README.$v.md" >/dev/null 2>&1; then
      echo "$v"; return
    fi
  done
  echo "unknown"
}

if [ $# -eq 0 ]; then
  cur=$(current)
  if [ "$cur" = "unknown" ]; then
    echo "현재 README.md는 어떤 variant와도 일치하지 않습니다 (직접 수정된 상태)."
    echo "사용 가능한 버전: ${VARIANTS[*]}"
  else
    lbl="LABEL_$cur"; echo "현재 버전: $cur (${!lbl})"
  fi
  exit 0
fi

TARGET="$1"; shift || true
SRC="variants/README.$TARGET.md"

if [ ! -f "$SRC" ]; then
  echo "오류: $SRC 가 없습니다. 사용 가능한 버전: ${VARIANTS[*]}" >&2
  exit 1
fi

PREV=$(current)
cp "$SRC" README.md
lbl="LABEL_$TARGET"
echo "✅ README.md → $TARGET (${!lbl})   [이전: $PREV]"

if [ "${1:-}" = "--push" ]; then
  if git diff --quiet README.md; then
    echo "변경 없음 — 푸시 생략"
    exit 0
  fi
  git add README.md
  git commit -q -m "docs: 프로필 대문을 ${!lbl} 버전으로 전환"
  git push origin main
  echo "✅ 푸시 완료"
else
  git --no-pager diff --stat README.md || true
  echo
  echo "확인 후 반영하려면:  ./switch-profile.sh $TARGET --push"
fi
