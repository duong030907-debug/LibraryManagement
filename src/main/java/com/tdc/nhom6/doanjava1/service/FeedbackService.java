package com.tdc.nhom6.doanjava1.service;

import com.tdc.nhom6.doanjava1.model.*;
import org.springframework.stereotype.Service;
import java.util.*;
import java.util.stream.Collectors;

@Service
public class FeedbackService {
    private final List<Feedback> items = new ArrayList<>();
    private long nextId = 1;

    public synchronized void send(Account account, String title, String content) {
        requireActive(account);
        title = title == null ? "" : title.strip();
        content = content == null ? "" : content.strip();
        if (title.isEmpty() || title.length() > 150)
            throw new IllegalArgumentException("Tiêu đề phải có từ 1 đến 150 ký tự.");
        if (content.isEmpty() || content.length() > 2000)
            throw new IllegalArgumentException("Nội dung phải có từ 1 đến 2000 ký tự.");
        items.add(0, new Feedback(nextId++, account.getId(), account.getFullName(), title, content));
    }

    public synchronized List<Feedback> findVisible(Account account) {
        requireActive(account);
        return items.stream().filter(f -> account.canManage() || account.getId().equals(f.getAccountId()))
            .collect(Collectors.toList());
    }

    public synchronized void resolve(Account account, Long id) {
        requireActive(account);
        if (!account.canManage()) throw new IllegalArgumentException("Bạn không có quyền xử lý phản hồi.");
        Feedback f = items.stream().filter(x -> x.getId().equals(id)).findFirst()
            .orElseThrow(() -> new IllegalArgumentException("Không tìm thấy phản hồi."));
        if (!f.isResolved()) f.setHandledBy(account.getFullName());
    }

    private void requireActive(Account account) {
        if (account == null || !account.isActive()) throw new IllegalArgumentException("Tài khoản không hợp lệ.");
    }
}
