# 판다리아 통합 한글 패치

**EmuCoach Premium 8.1** · 판다리아 5.4.8 · 빌드 18414 · 한국어

[최신 정식 릴리즈](https://github.com/hilch1981-prog/emucoach-korean-patch/releases/latest)　·　[전체 변경 기록](https://github.com/hilch1981-prog/emucoach-korean-patch/releases)

EmuCoach Premium 8.1용 한글 번역과 선택형 봇 기능을 모았습니다. **판다리아 통합 런처 3.1 이상에서 사용하는 자료 묶음**입니다. 서버와 게임 실행 파일, 계정, 사용자 DB, 한국어 게임 음성·MPQ, AI 모델은 포함하지 않습니다.

| 폴더 | 내용 |
| --- | --- |
| `sql` | 퀘스트, 보상, NPC, 아이템, 시스템 메시지, 도움말, 상점, 펫, 봇 이름과 기술 등 |
| `dbc` | 지역 및 펫 종류 이름 |
| `conf` | 한글 설정 설명 양식. 값은 의도적으로 비어 있습니다. |

### 설치하기

1. 기존 서버가 있다면 캐릭터를 저장하고 게임을 종료하세요.
2. 판다리아 통합 런처에서 대상 EmuCoach Premium 8.1 폴더를 연결합니다.
3. **통합 설치 → 한글 패치**에서 번역과 필요한 봇 기능을 고르고 적용 예정 목록을 확인합니다.
4. 적용 후 서버 기동을 확인하세요. 업데이트는 **GitHub 업데이트** 화면에서 관리할 수 있습니다.

**주의** — 빈 설정 양식을 서버에 직접 덮어쓰거나 SQL 파일을 이름 순서대로 일괄 실행하지 마세요. 설치기가 스키마와 실행 순서를 구분하며, DB를 변경하기 전에 서버를 종료하고 원본을 백업합니다. 봇 배치·길드·경매장은 선택 기능입니다. 운영 중 적용은 플레이어 접속이 모두 끝난 뒤 진행하세요.

### 이후 번역 수정

기존 배포본에 추가로 반영할 문구는 `sql/updates/0001_example.sql`처럼 번호가 증가하는 world DB용 UTF-8 SQL로 관리합니다. 한 번 적용된 번호와 내용은 유지하고 다음 번호에 수정문을 추가하세요. 각 파일은 반복 실행해도 같은 결과가 되도록 작성하세요. 이 방식은 기존 설치와 새 설치에 모두 적용됩니다.

### 업데이트와 확인값

릴리즈에 있는 `EmuCoach-8.1.update`는 런처가 확인하는 서명된 배포 정보입니다. 수동 다운로드 시 `SHA256SUMS.txt`로 ZIP의 SHA-256을 비교할 수 있습니다. GitHub 하단의 **Source code** 압축본에는 저장소 폴더가 한 단계 더 들어 있습니다.

[GM MINI BAR](https://github.com/hilch1981-prog/emucoach-gm-addon/releases/latest)　·　[봇 대화 · Bot Chat KR](https://github.com/hilch1981-prog/emucoach-botchat-kr/releases/latest)
