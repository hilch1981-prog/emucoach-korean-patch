# 판다리아 통합 한글 패치

**EmuCoach Premium 8.1** · 판다리아 5.4.8 · 빌드 18414 · 한국어

[최신 정식 릴리즈](https://github.com/hilch1981-prog/emucoach-korean-patch/releases/latest)　·　[전체 변경 기록](https://github.com/hilch1981-prog/emucoach-korean-patch/releases)

EmuCoach Premium 8.1용 한글 번역, 월드 DB 오류 수정과 봇 기능을 모았습니다. **[판다리아 통합 런처 3.1.1 이상](https://github.com/hilch1981-prog/emucoach-pandaria-launcher/releases/latest)**을 권장합니다. 서버와 게임 실행 파일, 계정, 사용자 DB, 한국어 게임 음성·MPQ, AI 모델은 포함하지 않습니다.

| 폴더 | 내용 |
| --- | --- |
| `sql` | 퀘스트, 보상, NPC, 아이템, 시스템 메시지, 도움말, 상점, 펫, 봇 이름과 기술 등 |
| `sql/updates` | 추가 번역과 월드 DB 오류 수정을 순서대로 적용하는 선택적 배포 자료 |
| `dbc` | 지역 및 펫 종류 이름 |
| `conf` | 한글 설정 설명 양식. 값은 의도적으로 비어 있습니다. |

### 설치하기

1. 기존 서버가 있다면 캐릭터를 저장하고 게임을 종료하세요.
2. 판다리아 통합 런처에서 대상 EmuCoach Premium 8.1 폴더를 연결합니다.
3. **통합 설치 → 한글 패치**에서 번역과 필요한 봇 기능을 고르고 적용 예정 목록을 확인합니다.
4. 적용 후 서버 기동을 확인하세요. 업데이트는 **GitHub 업데이트** 화면에서 관리할 수 있습니다.

**주의** — 빈 설정 양식을 서버에 직접 덮어쓰거나 SQL 파일을 이름 순서대로 일괄 실행하지 마세요. 설치기가 스키마와 실행 순서를 구분하며, DB를 변경하기 전에 서버를 종료하고 원본을 백업합니다. 봇 배치·길드·경매장은 기본 선택되며 필요하면 끌 수 있습니다. 운영 중 적용은 플레이어 접속이 모두 끝난 뒤 진행하세요.

### 번역과 월드 DB 오류 수정

[**DB 수정 파일 작성 · 배포 · 복구 안내**](DB-수정-안내.md)

- 번역과 월드 DB 오류 수정을 같은 릴리즈로 배포할 수 있습니다. DB 수정만 추가되는 경우에도 같은 자동 업데이트 채널을 사용합니다.
- `sql/updates/0001_text_quest.sql`과 `sql/updates/0002_dbfix_quest.sql`처럼 번호를 이어서 추가합니다. 기존 파일의 이름과 내용은 그대로 둡니다. 번호와 SHA-256으로 중복 적용을 방지합니다.
- DB 수정을 적용하기 전 전체 DB를 백업합니다. 3.1.1부터 SQL 실행 또는 확인 실패 시 작업을 중단하고, 서버가 안전하게 종료된 것을 확인한 뒤 작업 직전 DB를 복구합니다.
- 처음 설치할 때는 런처에서 직접 선택 적용하세요. 이후 게임과 서버가 꺼져 있고 런처가 켜져 있을 때 설치한 패치를 자동으로 갱신합니다.

### 업데이트와 확인값

릴리즈에 있는 `EmuCoach-8.1.update`는 런처가 확인하는 서명된 배포 정보입니다. 수동 다운로드 시 `SHA256SUMS.txt`로 ZIP의 SHA-256을 비교할 수 있습니다. GitHub 하단의 **Source code** 압축본에는 저장소 폴더가 한 단계 더 들어 있습니다.

[GM MINI BAR](https://github.com/hilch1981-prog/emucoach-gm-addon/releases/latest)　·　[봇 대화 · Bot Chat KR](https://github.com/hilch1981-prog/emucoach-botchat-kr/releases/latest)
