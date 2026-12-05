# yologram-web-v1

React 기반 하이브리드 웹 애플리케이션. 투자/정치/기술 서비스를 반응형으로 제공.

## 기술 스택

- React 19 + React Router 7
- Vite + TypeScript
- Ant Design + CSS Modules
- Jotai (상태 관리), axios + TanStack Query (API 통신)
- react-markdown (뉴스 요약 렌더)
- Vitest + Testing Library + MSW (테스트), ESLint + Prettier
- Yarn Berry (non-zero-install), Node 24

## 데모

- [https://web.v1.yologram.link/](https://web.v1.yologram.link/): React.js + Spring Boot MVC
- 테스트 계정: `tester0@yologram.link` / `tester0@`

## 실행

```bash
yarn install
yarn start:dev    # http://localhost:3001
```

## 빌드

```bash
yarn build:prod
```

## 테스트

- vitest + Testing Library + msw

## 디렉토리 구조

```
src/
├── components/
│   ├── layout/       → 반응형 레이아웃 (사이드바, 탭바)
│   └── common/       → 공통 UI 컴포넌트 (SubTabLayout, FilterChips)
├── pages/
│   ├── invest/       → 투자 (뉴스, 관심 뉴스, 커뮤니티, 정보)
│   ├── politics/     → 정치 (뉴스, 관심 뉴스, 커뮤니티, 정보)
│   ├── tech/         → 기술 (뉴스, 관심 뉴스, 커뮤니티, 채용)
│   ├── notifications/→ 알림
│   └── settings/     → 설정
├── hooks/            → 커스텀 훅
├── styles/           → 글로벌 스타일
└── types/            → 타입 선언
```

