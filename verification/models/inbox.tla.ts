// 動作確認用のサンプルモデル。XQの仕様ではない。
// 同じメッセージが再送されても、受信箱には1回しか保存されないことを確かめる。
let inFlight = 0;
let attempts = 0;
let seen = false;
let stored = 0;

export const send = () => {
    if (attempts < 3) {
        attempts += 1;
        inFlight += 1;
    }
};

export const lose = () => {
    if (inFlight > 0) inFlight -= 1;
};

export const receive = () => {
    if (inFlight > 0) {
        inFlight -= 1;
        if (!seen) {
            seen = true;
            stored += 1;
        }
    }
};

export const storedAtMostOnce = () => stored <= 1;
export const neverStoredBeforeSend = () => stored <= attempts;
