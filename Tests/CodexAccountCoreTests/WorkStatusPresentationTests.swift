import CodexAccountMenuBarModel

func workStatusPresentationTests() -> [TestCase] {
    [
        TestCase("WorkStatusPresentation splits automatic token results without losing details") {
            let message = "리셋 감지: 계정 A 5h\n자동 토큰 사용: 계정 A, 계정 B\n입력 100 · 출력 50 토큰\n응답: 긴 설명입니다.\n두 번째 줄입니다."
            let presentation = WorkStatusPresentation(message: message)
            try expect(presentation?.summary == "리셋 감지: 계정 A 5h", "reset summary changed")
            try expect(
                presentation?.details == "자동 토큰 사용: 계정 A, 계정 B\n입력 100 · 출력 50 토큰\n응답: 긴 설명입니다.\n두 번째 줄입니다.",
                "account results or response lines were lost"
            )
        },
        TestCase("WorkStatusPresentation leaves short status visible without a disclosure") {
            let presentation = WorkStatusPresentation(message: "계정을 등록했습니다.")
            try expect(presentation?.summary == "계정을 등록했습니다.", "short status changed")
            try expect(presentation?.details == nil, "short status created empty details")
        },
        TestCase("WorkStatusPresentation preserves single-line recovery instructions") {
            let message = "회사 계정은 복구했지만 Codex 앱 실행을 확인하지 못했습니다. 복구를 다시 시도하지 말고 앱만 직접 여세요."
            let presentation = WorkStatusPresentation(message: message)
            try expect(presentation?.summary == message, "recovery instructions were truncated")
            try expect(presentation?.details == nil, "recovery instructions were hidden in details")
        },
        TestCase("WorkStatusPresentation omits missing and blank status") {
            for message: String? in [nil, "", " \n\t\r\n "] {
                try expect(WorkStatusPresentation(message: message) == nil, "blank status created a disclosure")
            }
        },
        TestCase("WorkStatusPresentation handles trailing blank lines without empty details") {
            let presentation = WorkStatusPresentation(message: "  요청 성공\n\n \t")
            try expect(presentation?.summary == "요청 성공", "status whitespace was not trimmed")
            try expect(presentation?.details == nil, "blank trailing lines became details")
        },
        TestCase("WorkStatusPresentation handles CRLF and preserves paragraph breaks") {
            let presentation = WorkStatusPresentation(message: "요청 성공\r\n입력 100 토큰\n\n응답: 설명")
            try expect(presentation?.summary == "요청 성공", "CRLF changed the summary")
            try expect(presentation?.details == "입력 100 토큰\n\n응답: 설명", "paragraph breaks changed")
        },
    ]
}
