
import { useCallback, useEffect, useState } from "react";
import {
  Home, Compass, Users, UserPlus, MessageCircle, Settings,
  LogOut, Search, Send, ArrowLeft, Lock, Mail, User, Sun, Moon,
  Sparkles, Check, X, RefreshCw, Camera, ImagePlus, ShieldBan, Info,
  Trash2, Eye, Clock, KeyRound, UserRound, Pencil, Reply
} from "lucide-react";
import { supabase } from "./supabase";

const NAV = [
  { id: "home", label: "Home", icon: Home },
  { id: "discover", label: "Discover", icon: Compass },
  { id: "requests", label: "Requests", icon: UserPlus },
  { id: "friends", label: "Friends", icon: Users },
  { id: "chat", label: "Chat", icon: MessageCircle },
  { id: "profile", label: "My Profile", icon: UserRound },
  { id: "settings", label: "Settings", icon: Settings },
  { id: "about", label: "About KERNWERK", icon: Info }
];

const BUCKET = "profile-photos";
const CHAT_BUCKET = "chat-photos";
const CHAT_IMAGE_PREFIX = "__KERNWERK_CHAT_IMAGE__:";
const USERNAME_REGEX = /^[a-zA-Z0-9._-]{3,24}$/;

export default function App() {
  const [session, setSession] = useState(null);
  const [loading, setLoading] = useState(true);
  const [authMode, setAuthMode] = useState("login");
  const [recoveryMode, setRecoveryMode] = useState(false);
  const [page, setPage] = useState("home");

  const [theme, setTheme] = useState(() => {
    const saved = window.localStorage.getItem("kernwerk-theme");
    return ["dark", "light", "warm"].includes(saved) ? saved : "light";
  });

  const [accentColor, setAccentColor] = useState(() =>
    window.localStorage.getItem("kernwerk-accent") || "#a855f7"
  );

  useEffect(() => {
    window.localStorage.setItem("kernwerk-theme", theme);
    window.localStorage.setItem("kernwerk-accent", accentColor);
  }, [theme, accentColor]);

  const [username, setUsername] = useState("");
  const [email, setEmail] = useState("");
  const [forgotIdentifier, setForgotIdentifier] = useState("");
  const [password, setPassword] = useState("");
  const [displayName, setDisplayName] = useState("");
  const [newPassword, setNewPassword] = useState("");
  const [confirmPassword, setConfirmPassword] = useState("");
  const [settingsPassword, setSettingsPassword] = useState("");
  const [confirmSettingsPassword, setConfirmSettingsPassword] = useState("");

  const [profiles, setProfiles] = useState([]);
  const [friends, setFriends] = useState([]);
  const [requests, setRequests] = useState([]);
  const [sentRequests, setSentRequests] = useState([]);
  const [messages, setMessages] = useState([]);
  const [activeFriend, setActiveFriend] = useState(null);
  const [selectedProfile, setSelectedProfile] = useState(null);

  const [myProfile, setMyProfile] = useState(null);
  const [avatarUrl, setAvatarUrl] = useState("");
  const [gallery, setGallery] = useState([]);
  const [blockedUsers, setBlockedUsers] = useState([]);

  const [search, setSearch] = useState("");
  const [chatSearch, setChatSearch] = useState("");
  const [messageText, setMessageText] = useState("");
  const [replyingTo, setReplyingTo] = useState(null);
  const [editingMessageId, setEditingMessageId] = useState(null);
  const [editText, setEditText] = useState("");

  const [toast, setToast] = useState("");
  const [busy, setBusy] = useState(false);
  const [autoLogout, setAutoLogout] = useState(false);
  const [autoLogoutMinutes, setAutoLogoutMinutes] = useState(15);

  const notify = useCallback((message) => {
    setToast(message);
    window.setTimeout(() => setToast(""), 3500);
  }, []);

  useEffect(() => {
    let mounted = true;

    supabase.auth.getSession().then(({ data, error }) => {
      if (!mounted) return;
      if (error) notify(error.message);
      setSession(data?.session ?? null);
      setLoading(false);
    });

    const { data: listener } = supabase.auth.onAuthStateChange(
      (event, newSession) => {
        if (!mounted) return;
        setSession(newSession);

        if (event === "PASSWORD_RECOVERY") {
          setRecoveryMode(true);
        }

        if (event === "SIGNED_OUT") {
          setRecoveryMode(false);
          setPage("home");
          setActiveFriend(null);
        }
      }
    );

    return () => {
      mounted = false;
      listener.subscription.unsubscribe();
    };
  }, [notify]);

  useEffect(() => {
    if (session?.user?.id) {
      loadAppData();
    } else {
      setProfiles([]);
      setFriends([]);
      setRequests([]);
      setSentRequests([]);
      setGallery([]);
      setMyProfile(null);
      setAvatarUrl("");
      setMessages([]);
    }
  }, [session?.user?.id]);

  useEffect(() => {
    if (session?.user && activeFriend) {
      loadMessages();
    } else {
      setMessages([]);
    }
  }, [activeFriend?.id, session?.user?.id]);

  // Inactivity logout
  useEffect(() => {
    if (!session?.user || !autoLogout) return;

    let timeout;

    const resetTimer = () => {
      window.clearTimeout(timeout);
      timeout = window.setTimeout(async () => {
        await supabase.auth.signOut();
        notify("You were logged out due to inactivity.");
      }, autoLogoutMinutes * 60 * 1000);
    };

    const events = [
      "mousedown", "mousemove", "keydown",
      "scroll", "touchstart", "click"
    ];

    events.forEach(event =>
      window.addEventListener(event, resetTimer, { passive: true })
    );

    resetTimer();

    return () => {
      window.clearTimeout(timeout);
      events.forEach(event =>
        window.removeEventListener(event, resetTimer)
      );
    };
  }, [session?.user?.id, autoLogout, autoLogoutMinutes, notify]);

  async function getSignedImage(path) {
    if (!path) return "";

    const { data, error } = await supabase.storage
      .from(BUCKET)
      .createSignedUrl(path, 3600);

    return error ? "" : data?.signedUrl || "";
  }

  async function getSignedChatImage(path) {
    if (!path) return "";

    const { data, error } = await supabase.storage
      .from(CHAT_BUCKET)
      .createSignedUrl(path, 3600);

    return error ? "" : data?.signedUrl || "";
  }

  async function loadAppData() {
    const userId = session?.user?.id;
    if (!userId) return;

    const [
      profileResult,
      requestResult,
      ownResult,
      blockResult,
      photoResult
    ] = await Promise.all([
      supabase.from("public_profiles")
        .select("id, username, display_name, avatar_path")
        .neq("id", userId)
        .limit(200),

      supabase.from("friend_requests")
        .select("id, sender_id, receiver_id, status")
        .or(`sender_id.eq.${userId},receiver_id.eq.${userId}`),

      supabase.from("profiles")
        .select("id, username, display_name, avatar_path, auto_logout_enabled, auto_logout_minutes")
        .eq("id", userId)
        .maybeSingle(),

      supabase.from("user_blocks")
        .select("blocked_id")
        .eq("blocker_id", userId),

      supabase.from("profile_photos")
        .select("id, owner_id, storage_path, caption, created_at")
        .order("created_at", { ascending: false })
    ]);

    if (profileResult.error) notify("Profiles: " + profileResult.error.message);
    if (requestResult.error) notify("Requests: " + requestResult.error.message);
    if (ownResult.error) notify("Profile: " + ownResult.error.message);
    if (blockResult.error) notify("Blocks: " + blockResult.error.message);

    const blockedIds = (blockResult.data || []).map(b => b.blocked_id);
    setBlockedUsers(blockedIds);

    const allProfiles = await Promise.all(
      (profileResult.data || [])
        .filter(p => !blockedIds.includes(p.id))
        .map(async p => ({
          ...p,
          avatarUrl: await getSignedImage(p.avatar_path)
        }))
    );

    setProfiles(allProfiles);

    const own = ownResult.data;

    if (own) {
      setMyProfile(own);
      setDisplayName(own.display_name || "");
      setAutoLogout(Boolean(own.auto_logout_enabled));
      setAutoLogoutMinutes(own.auto_logout_minutes || 15);
      setAvatarUrl(await getSignedImage(own.avatar_path));
    }

    const allRequests = (requestResult.data || []).filter(
      r => !blockedIds.includes(r.sender_id) &&
        !blockedIds.includes(r.receiver_id)
    );

    const accepted = allRequests.filter(r => r.status === "accepted");

    const friendIds = accepted.map(r =>
      r.sender_id === userId ? r.receiver_id : r.sender_id
    );

    setFriends(allProfiles.filter(p => friendIds.includes(p.id)));

    setRequests(allRequests.filter(
      r => r.receiver_id === userId && r.status === "pending"
    ));

    setSentRequests(allRequests.filter(
      r => r.sender_id === userId && r.status === "pending"
    ));

    if (!photoResult.error) {
      const visiblePhotos = (photoResult.data || []).filter(
        photo => photo.caption !== "__avatar__"
      );

      const photosWithUrls = await Promise.all(
        visiblePhotos.map(async photo => ({
          ...photo,
          url: await getSignedImage(photo.storage_path)
        }))
      );

      setGallery(photosWithUrls.filter(p => p.url));
    }
  }

  // Load text messages and generate signed URLs for chat photos.
  async function loadMessages() {
    if (!activeFriend || !session?.user) return;

    const userId = session.user.id;
    const friendId = activeFriend.id;

    const { data, error } = await supabase
      .from("messages")
      .select("*")
      .or(
        `and(sender_id.eq.${userId},receiver_id.eq.${friendId}),and(sender_id.eq.${friendId},receiver_id.eq.${userId})`
      )
      .order("created_at", { ascending: true });

    if (error) {
      notify("Could not load messages: " + error.message);
      return;
    }

    const messagesWithImages = await Promise.all(
      (data || []).map(async message => {
        if (message.content?.startsWith(CHAT_IMAGE_PREFIX)) {
          const imagePath = message.content.slice(CHAT_IMAGE_PREFIX.length);

          return {
            ...message,
            imagePath,
            imageUrl: await getSignedChatImage(imagePath)
          };
        }

        return {
          ...message,
          imagePath: null,
          imageUrl: null
        };
      })
    );

    setMessages(messagesWithImages);
  }

  // REAL-TIME FRIEND REQUEST UPDATES
  useEffect(() => {
    if (!session?.user?.id) return;
    const userId = session.user.id;

    const channel = supabase
      .channel(`friend-requests-${userId}`)
      .on("postgres_changes", {
        event: "*",
        schema: "public",
        table: "friend_requests"
      }, () => loadAppData())
      .subscribe();

    return () => { supabase.removeChannel(channel); };
  }, [session?.user?.id]);

  // REAL-TIME CHAT MESSAGE UPDATES
  useEffect(() => {
    if (!session?.user?.id || !activeFriend?.id) return;
    const userId = session.user.id;
    const friendId = activeFriend.id;

    const channel = supabase
      .channel(`messages-${userId}-${friendId}`)
      .on("postgres_changes", {
        event: "*",
        schema: "public",
        table: "messages"
      }, () => loadMessages())
      .subscribe();

    return () => { supabase.removeChannel(channel); };
  }, [session?.user?.id, activeFriend?.id]);
  async function handleAuth(event) {
    event.preventDefault();
    setBusy(true);

    try {
      if (authMode === "signup") {
        const cleanUsername = username.trim().toLowerCase();

        if (!USERNAME_REGEX.test(cleanUsername)) {
          throw new Error(
            "Username must be 3-24 characters. Use letters, numbers, dots, _ or -."
          );
        }

        const { data: existing, error: checkError } = await supabase
          .from("public_profiles")
          .select("id")
          .ilike("username", cleanUsername)
          .limit(1);

        if (checkError) throw checkError;
        if (existing?.length) {
          throw new Error("This username is already taken. Try another one.");
        }

        const { error } = await supabase.auth.signUp({
          email: email.trim(),
          password,
          options: {
            data: {
              username: cleanUsername,
              display_name: displayName.trim() || cleanUsername
            }
          }
        });

        if (error) throw error;

        notify("Account created successfully!");
        setAuthMode("login");
        setPassword("");
      } else {
        const { error } = await supabase.auth.signInWithPassword({
          email: email.trim(),
          password
        });

        if (error) throw error;
        notify("Welcome back!");
      }
    } catch (error) {
      if (
        error.message?.toLowerCase().includes("duplicate") ||
        error.message?.toLowerCase().includes("unique")
      ) {
        notify("This username is already taken. Please choose another.");
      } else {
        notify(error.message || "Authentication failed.");
      }
    } finally {
      setBusy(false);
    }
  }

  async function handleForgotPassword(event) {
    event.preventDefault();

    const identifier = forgotIdentifier.trim();

    if (!identifier) {
      notify("Enter your username or registered email.");
      return;
    }

    setBusy(true);

    try {
      const { error } = await supabase.functions.invoke("forgot-password", {
        body: {
          identifier,
          redirectTo: window.location.origin
        }
      });

      if (error) throw error;

      notify(
        "If an account matches, a password reset link has been sent to its registered email."
      );

      setForgotIdentifier("");
      setAuthMode("login");
    } catch (error) {
      notify(error.message || "Could not send reset email. Please try again.");
    } finally {
      setBusy(false);
    }
  }

  async function handlePasswordUpdate(event) {
    event.preventDefault();

    if (newPassword.length < 8) {
      return notify("Password must be at least 8 characters.");
    }

    if (newPassword !== confirmPassword) {
      return notify("Passwords do not match.");
    }

    setBusy(true);

    const { error } = await supabase.auth.updateUser({
      password: newPassword
    });

    setBusy(false);

    if (error) return notify(error.message);

    setRecoveryMode(false);
    setNewPassword("");
    setConfirmPassword("");

    window.history.replaceState(
      {},
      document.title,
      window.location.pathname
    );

    notify("Your password has been updated!");
  }

  async function changePassword(event) {
    event.preventDefault();

    if (settingsPassword.length < 8) {
      return notify("Password must be at least 8 characters.");
    }

    if (settingsPassword !== confirmSettingsPassword) {
      return notify("Passwords do not match.");
    }

    const { error } = await supabase.auth.updateUser({
      password: settingsPassword
    });

    if (error) return notify(error.message);

    setSettingsPassword("");
    setConfirmSettingsPassword("");
    notify("Password changed successfully!");
  }

  async function logout() {
    const { error } = await supabase.auth.signOut();

    if (error) {
      notify(error.message);
    } else {
      setSession(null);
      setPage("home");
      setActiveFriend(null);
      notify("Logged out successfully.");
    }
  }

  async function sendFriendRequest(receiverId) {
    if (blockedUsers.includes(receiverId)) {
      return notify("Unblock this user first.");
    }

    const { error } = await supabase.from("friend_requests").insert({
      sender_id: session.user.id,
      receiver_id: receiverId,
      status: "pending"
    });

    if (error) {
      notify(
        error.message.toLowerCase().includes("duplicate")
          ? "Request already exists."
          : error.message
      );
      return;
    }

    notify("Friend request sent!");
    loadAppData();
  }

  async function respondToRequest(requestId, status) {
    const { error } = await supabase
      .from("friend_requests")
      .update({ status })
      .eq("id", requestId)
      .eq("receiver_id", session.user.id);

    if (error) return notify(error.message);

    notify(
      status === "accepted"
        ? "Friend request accepted!"
        : "Request rejected."
    );

    loadAppData();
  }

  async function removeFriend(friend) {
    if (!window.confirm(
      `Remove ${friend.display_name || friend.username} from your friends?`
    )) return;

    const { error } = await supabase
      .from("friend_requests")
      .delete()
      .eq("status", "accepted")
      .or(
        `and(sender_id.eq.${session.user.id},receiver_id.eq.${friend.id}),and(sender_id.eq.${friend.id},receiver_id.eq.${session.user.id})`
      );

    if (error) return notify(error.message);

    if (activeFriend?.id === friend.id) {
      setActiveFriend(null);
    }

    notify("Friend removed.");
    loadAppData();
  }

  async function blockUser(user) {
    if (!window.confirm(
      `Block ${user.display_name || user.username}? They won't be able to interact with you.`
    )) return;

    const { error } = await supabase.from("user_blocks").insert({
      blocker_id: session.user.id,
      blocked_id: user.id
    });

    if (
      error &&
      !error.message.toLowerCase().includes("duplicate")
    ) {
      return notify(error.message);
    }

    await supabase.from("friend_requests").delete().or(
      `and(sender_id.eq.${session.user.id},receiver_id.eq.${user.id}),and(sender_id.eq.${user.id},receiver_id.eq.${session.user.id})`
    );

    if (activeFriend?.id === user.id) {
      setActiveFriend(null);
    }

    setSelectedProfile(null);
    notify("User blocked.");
    loadAppData();
  }

  async function unblockUser(userId) {
    const { error } = await supabase.from("user_blocks")
      .delete()
      .eq("blocker_id", session.user.id)
      .eq("blocked_id", userId);

    if (error) return notify(error.message);

    notify("User unblocked.");
    loadAppData();
  }

  // Send a normal text message, optionally with a reply reference.
  async function sendMessage(event) {
    event.preventDefault();

    if (!messageText.trim() || !activeFriend) return;

    const content = messageText.trim();
    const replyId = replyingTo?.id || null;

    setMessageText("");

    const { error } = await supabase.from("messages").insert({
      sender_id: session.user.id,
      receiver_id: activeFriend.id,
      content,
      reply_to: replyId
    });

    if (error) {
      notify("Message failed: " + error.message);
      setMessageText(content);
      return;
    }

    setReplyingTo(null);
    await loadMessages();
  }

  // Upload and send a chat photo.
  async function sendChatPhoto(event) {
    const file = event.target.files?.[0];

    // Reset input so the same photo can be selected again.
    event.target.value = "";

    if (!file || !activeFriend) return;

    if (!file.type.startsWith("image/")) {
      return notify("Please select an image.");
    }

    if (file.size > 5 * 1024 * 1024) {
      return notify("Chat photo must be smaller than 5 MB.");
    }

    setBusy(true);

    let uploadedPath = null;

    try {
      const extension =
        file.name.split(".").pop()?.toLowerCase() || "jpg";

      const safeName = `${Date.now()}-${Math.random()
        .toString(36)
        .slice(2)}.${extension}`;

      uploadedPath = `${session.user.id}/${safeName}`;

      const { error: uploadError } = await supabase.storage
        .from(CHAT_BUCKET)
        .upload(uploadedPath, file, {
          contentType: file.type,
          upsert: false
        });

      if (uploadError) throw uploadError;

      const { error: messageError } = await supabase
        .from("messages")
        .insert({
          sender_id: session.user.id,
          receiver_id: activeFriend.id,
          content: CHAT_IMAGE_PREFIX + uploadedPath,
          reply_to: replyingTo?.id || null
        });

      if (messageError) {
        await supabase.storage
          .from(CHAT_BUCKET)
          .remove([uploadedPath]);

        throw messageError;
      }

      setReplyingTo(null);
      notify("Photo sent!");
      await loadMessages();
    } catch (error) {
      notify("Photo send failed: " + error.message);
    } finally {
      setBusy(false);
    }
  }

  // Start editing one of your own text messages.
  function startEditingMessage(message) {
    if (message.sender_id !== session.user.id) return;
    if (message.imagePath) return;

    setEditingMessageId(message.id);
    setEditText(message.content);
    setReplyingTo(null);
  }

  // Save edited message.
  async function saveEditedMessage(messageId) {
    const content = editText.trim();

    if (!content) {
      return notify("Message cannot be empty.");
    }

    const { error } = await supabase
      .from("messages")
      .update({ content })
      .eq("id", messageId)
      .eq("sender_id", session.user.id);

    if (error) {
      return notify("Could not edit message: " + error.message);
    }

    setEditingMessageId(null);
    setEditText("");

    notify("Message updated.");
    await loadMessages();
  }

  function cancelEditingMessage() {
    setEditingMessageId(null);
    setEditText("");
  }

  // Delete one of your own messages.
  async function deleteMessage(message) {
    if (message.sender_id !== session.user.id) return;

    if (!window.confirm("Are you sure you want to delete this message?")) {
      return;
    }

    const { error } = await supabase
      .from("messages")
      .delete()
      .eq("id", message.id)
      .eq("sender_id", session.user.id);

    if (error) {
      return notify("Could not delete message: " + error.message);
    }

    // Remove the associated image from storage if this was a photo.
    if (message.imagePath) {
      const { error: storageError } = await supabase.storage
        .from(CHAT_BUCKET)
        .remove([message.imagePath]);

      if (storageError) {
        notify("Message deleted, but its stored photo could not be removed.");
      } else {
        notify("Message deleted.");
      }
    } else {
      notify("Message deleted.");
    }

    if (editingMessageId === message.id) {
      cancelEditingMessage();
    }

    await loadMessages();
  }

  // Select a message to reply to.
  function replyToMessage(message) {
    setReplyingTo(message);
    setEditingMessageId(null);
    setEditText("");
  }

  function getMessagePreview(message) {
    if (!message) return "";

    if (message.imagePath) return "ðŸ“· Photo";

    return message.content || "Message";
  }

  async function saveProfile(event) {
    event.preventDefault();

    const { error } = await supabase.from("profiles")
      .update({ display_name: displayName.trim() })
      .eq("id", session.user.id);

    if (error) return notify(error.message);

    notify("Profile updated!");
    loadAppData();
  }

  async function saveAutoLogout(enabled, minutes = autoLogoutMinutes) {
    const { error } = await supabase.from("profiles")
      .update({
        auto_logout_enabled: enabled,
        auto_logout_minutes: Number(minutes)
      })
      .eq("id", session.user.id);

    if (error) return notify(error.message);

    setAutoLogout(enabled);
    setAutoLogoutMinutes(Number(minutes));
    notify("Auto logout settings saved.");
  }

  async function uploadImage(file, isAvatar = false) {
    if (!file) return;

    if (!file.type.startsWith("image/")) {
      return notify("Please select an image.");
    }

    if (file.size > 5 * 1024 * 1024) {
      return notify("Image must be smaller than 5 MB.");
    }

    setBusy(true);

    try {
      const extension =
        file.name.split(".").pop()?.toLowerCase() || "jpg";

      const path = `${session.user.id}/${isAvatar ? "avatar" : "gallery"}-${Date.now()}.${extension}`;

      const { error: uploadError } = await supabase.storage
        .from(BUCKET)
        .upload(path, file, {
          contentType: file.type,
          upsert: false
        });

      if (uploadError) throw uploadError;

      const { error: metadataError } = await supabase
        .from("profile_photos")
        .insert({
          owner_id: session.user.id,
          storage_path: path,
          caption: isAvatar ? "__avatar__" : ""
        });

      if (metadataError) {
        await supabase.storage.from(BUCKET).remove([path]);
        throw metadataError;
      }

      if (isAvatar) {
        const { error } = await supabase.from("profiles")
          .update({ avatar_path: path })
          .eq("id", session.user.id);

        if (error) throw error;
      }

      notify(
        isAvatar
          ? "Profile photo updated!"
          : "Photo added to your profile!"
      );

      await loadAppData();
    } catch (error) {
      notify(error.message || "Image upload failed.");
    } finally {
      setBusy(false);
    }
  }

  async function deletePhoto(photo) {
    if (!window.confirm("Delete this photo from your profile?")) return;

    const { error } = await supabase.from("profile_photos")
      .delete()
      .eq("id", photo.id)
      .eq("owner_id", session.user.id);

    if (error) return notify(error.message);

    await supabase.storage.from(BUCKET).remove([photo.storage_path]);

    notify("Photo deleted.");
    loadAppData();
  }

  function openProfile(profile) {
    setSelectedProfile(profile);
    setPage("profile");
  }

  const filteredProfiles = profiles.filter(p =>
    `${p.username} ${p.display_name || ""}`
      .toLowerCase()
      .includes(search.toLowerCase())
  );

  const filteredFriends = friends.filter(friend =>
    `${friend.display_name || ""} ${friend.username || ""}`
      .toLowerCase()
      .includes(chatSearch.trim().toLowerCase())
  );

  const requestedIds = sentRequests.map(r => r.receiver_id);
  const friendIds = friends.map(f => f.id);
  const currentProfile = myProfile || {};

  if (loading) {
    return (
      <div className="loading-screen">
        <div className="animated-logo">
          <div className="logo-ring ring-one" />
          <div className="logo-ring ring-two" />
          <div className="logo-core"><Sparkles size={48} /></div>
        </div>
        <h1 className="loader-title">KERNWERK <span>NETWORK</span></h1>
        <div className="loader-divider" />
          <p className="presented-text">Your World. Your People. Your Universe.</p>
        <div className="loading-line"><span /></div>
        <p className="loader-caption">CONNECTING YOUR WORLD...</p>
      </div>
    );
  }

  if (!session || recoveryMode) {
    return (
      <div className="auth-screen">
        <div className="doodle doodle-one">âœ¦</div>
        <div className="doodle doodle-two">â™¡</div>
        <div className="doodle doodle-three">âœ§</div>
        <div className="doodle doodle-four">âš¡</div>

        <div className="auth-brand">
          <div className="brand-icon"><Sparkles /></div>
          <h1>KERNWERK</h1>
          <p>Your World. Your People. Your Universe.</p>
        </div>

        <div className="auth-card">
          {recoveryMode ? (
            <>
              <h2>Create new password</h2>
              <p>Choose a strong new password.</p>
              <form onSubmit={handlePasswordUpdate}>
                <label>New password</label>
                <div className="input-wrap">
                  <Lock />
                  <input
                    type="password"
                    value={newPassword}
                    onChange={e => setNewPassword(e.target.value)}
                    minLength={8}
                    required
                    placeholder="New password"
                  />
                </div>

                <label>Confirm password</label>
                <div className="input-wrap">
                  <Lock />
                  <input
                    type="password"
                    value={confirmPassword}
                    onChange={e => setConfirmPassword(e.target.value)}
                    minLength={8}
                    required
                    placeholder="Confirm password"
                  />
                </div>

                <button className="primary-btn" disabled={busy}>
                  {busy ? "Updating..." : "Update password"}
                </button>
              </form>
            </>
          ) : authMode === "forgot" ? (
            <>
              <h2>Forgot password?</h2>
              <p>Enter your username or registered email. You only need one.</p>

              <form onSubmit={handleForgotPassword}>
                <label>Username or email</label>
                <div className="input-wrap">
                  <User />
                  <input
                    type="text"
                    value={forgotIdentifier}
                    onChange={e => setForgotIdentifier(e.target.value)}
                    required
                    autoComplete="username"
                    placeholder="e.g. kartik.07 or you@email.com"
                  />
                </div>

                <button className="primary-btn" disabled={busy}>
                  {busy ? "Sending..." : "Send reset link"}
                </button>
              </form>

              <button
                className="text-btn"
                onClick={() => setAuthMode("login")}
              >
                Back to login
              </button>
            </>
          ) : (
            <>
              <div className="auth-tabs">
                <button
                  className={authMode === "login" ? "active" : ""}
                  onClick={() => setAuthMode("login")}
                >
                  Login
                </button>

                <button
                  className={authMode === "signup" ? "active" : ""}
                  onClick={() => setAuthMode("signup")}
                >
                  Create account
                </button>
              </div>

              <h2>
                {authMode === "login"
                  ? "Welcome back!"
                  : "Join the network"}
              </h2>

              <p>
                {authMode === "login"
                  ? "Sign in and reconnect with your people."
                  : "Create your account and find your community."}
              </p>

              <form onSubmit={handleAuth}>
                {authMode === "signup" && (
                  <>
                    <label>Username</label>
                    <div className="input-wrap">
                      <User />
                      <input
                        value={username}
                        onChange={e => setUsername(e.target.value)}
                        placeholder="kartik.07"
                        required
                      />
                    </div>

                    <small className="field-hint">
                      3-24 characters Â· letters, numbers, dots, _ and -
                    </small>

                    <label>Display name</label>
                    <div className="input-wrap">
                      <Sparkles />
                      <input
                        value={displayName}
                        onChange={e => setDisplayName(e.target.value)}
                        placeholder="Your display name"
                      />
                    </div>
                  </>
                )}

                <label>Email address</label>
                <div className="input-wrap">
                  <Mail />
                  <input
                    type="email"
                    value={email}
                    onChange={e => setEmail(e.target.value)}
                    placeholder="Enter your email"
                    required
                  />
                </div>

                <label>Password</label>
                <div className="input-wrap">
                  <Lock />
                  <input
                    type="password"
                    value={password}
                    onChange={e => setPassword(e.target.value)}
                    placeholder="Enter your password"
                    minLength={6}
                    required
                  />
                </div>

                {authMode === "login" && (
                  <button
                    type="button"
                    className="forgot-link"
                    onClick={() => setAuthMode("forgot")}
                  >
                    Forgot password?
                  </button>
                )}

                <button className="primary-btn" disabled={busy}>
                  {busy
                    ? "Please wait..."
                    : authMode === "login"
                      ? "Login to KERNWERK"
                      : "Create my account"}
                </button>
              </form>
            </>
          )}
        </div>

        <p className="auth-footer">
          Â© 2026 KERNWERK NETWORK Â· Presented by Kartik
        </p>

        {toast && <div className="toast">{toast}</div>}
      </div>
    );
  }

  const profileToShow = selectedProfile || currentProfile;
  const isOwnProfile =
    !selectedProfile || selectedProfile.id === session.user.id;

  const profilePhotos = gallery.filter(
    p => p.owner_id === profileToShow.id
  );

  const profileAvatar = isOwnProfile ? avatarUrl : "";

  return (
    <div
      className={`app-shell theme-${theme}`}
      style={{ "--user-accent": accentColor }}
    >
      <div className="ambient ambient-one" />
      <div className="ambient ambient-two" />

      <div className="doodle-layer" aria-hidden="true">
        <span className="doodle-star">âœ¦</span>
        <span className="doodle-smile">â˜»</span>
        <span className="doodle-cloud">â˜</span>
        <span className="doodle-spark">âœ§</span>
        <span className="doodle-heart">â™¡</span>
      </div>

      <aside className="sidebar">
        <div className="sidebar-brand">
          <div className="brand-icon"><Sparkles /></div>
          <div>
            <strong>KERNWERK</strong>
            <span>NETWORK</span>
          </div>
        </div>

        <div className="sidebar-label">MENU</div>

        <nav className="side-nav">
          {NAV.map(item => {
            const Icon = item.icon;

            return (
              <button
                key={item.id}
                className={page === item.id ? "nav-item active" : "nav-item"}
                onClick={() => {
                  setPage(item.id);
                  setSelectedProfile(null);
                  setActiveFriend(null);
                }}
              >
                <Icon size={19} />
                <span>{item.label}</span>

                {item.id === "requests" && requests.length > 0 && (
                  <b className="nav-count">{requests.length}</b>
                )}
              </button>
            );
          })}
        </nav>

        <div className="sidebar-bottom">
          <button
            className="mini-profile profile-link"
            onClick={() => openProfile(currentProfile)}
          >
            <div className="avatar">
              {avatarUrl ? (
                <img src={avatarUrl} alt="Profile" />
              ) : (
                (currentProfile.display_name ||
                  session.user.email ||
                  "K").charAt(0).toUpperCase()
              )}
            </div>

            <div className="mini-profile-info">
              <strong>
                {currentProfile.display_name ||
                  session.user.email?.split("@")[0]}
              </strong>
              <span>@{currentProfile.username || "member"}</span>
            </div>
          </button>

          <button className="logout-btn" onClick={logout}>
            <LogOut size={18} /> Log out
          </button>
        </div>
      </aside>

      <main className="main-content">
        <header className="topbar">
          <div>
            <span className="eyebrow">YOUR DIGITAL COMMUNITY</span>
            <h1>{NAV.find(n => n.id === page)?.label || "Home"}</h1>
          </div>

          <div className="topbar-actions">
            <button className="refresh-btn" onClick={loadAppData}>
              <RefreshCw size={18} />
            </button>
          </div>
        </header>

        {page === "about" && (
          <section className="page-section about-page" aria-labelledby="about-title">
            <div className="about-hero">
              <span className="eyebrow">A MORE PERSONAL DIGITAL WORLD</span>
              <h2 id="about-title">Your World. Your People.<br /><span>Your Universe.</span></h2>
              <p className="about-supporting">Not another social network. A universe built around your connections.</p>
              <div className="about-orbit" aria-hidden="true"><span /><span /><span /></div>
            </div>

            <div className="about-intro-grid">
              <article className="about-card about-lead-card">
                <span className="about-card-kicker">01 / THE IDEA</span>
                <h3>What is KERNWERK?</h3>
                <p>KERNWERK is a personal space to find your people, stay close, and share the moments and ideas that make your world yours.</p>
              </article>
              <article className="about-card">
                <span className="about-card-kicker">02 / THE REASON</span>
                <h3>Why KERNWERK exists</h3>
                <p>Digital life can feel crowded and distant. KERNWERK exists to make room for more intentional connections and a community that feels personal.</p>
              </article>
            </div>

            <div className="about-section-heading">
              <span className="eyebrow">WHAT WE BELIEVE</span>
              <h3>A universe shaped around people.</h3>
            </div>
            <div className="about-principles">
              <article className="about-card about-principle-card">
                <span className="about-index">A</span>
                <h3>Vision</h3>
                <p>A digital world where people feel connected, welcome, and free to be themselves.</p>
              </article>
              <article className="about-card about-principle-card">
                <span className="about-index">B</span>
                <h3>Mission</h3>
                <p>Build thoughtful tools that help people discover one another and nurture meaningful relationships.</p>
              </article>
              <article className="about-card about-principle-card">
                <span className="about-index">C</span>
                <h3>Privacy & trust</h3>
                <p>Trust should be part of the experience. We aim to give people clarity and control as they connect and share.</p>
              </article>
              <article className="about-card about-principle-card">
                <span className="about-index">D</span>
                <h3>Meaningful connections</h3>
                <p>Make space for genuine conversations and the people who matter to you.</p>
              </article>
              <article className="about-card about-principle-card">
                <span className="about-index">E</span>
                <h3>Personal expression</h3>
                <p>Your profile, photos, and chosen appearance make this space feel like your own.</p>
              </article>
            </div>

            <div className="about-pillars">
              <div>
                <span className="eyebrow">THE KERNWERK FRAMEWORK</span>
                <h3>Product pillars</h3>
                <p>Every part of KERNWERK starts with people and the connections they choose to build.</p>
              </div>
              <ul>
                <li><span>01</span> People first</li>
                <li><span>02</span> Intentional connection</li>
                <li><span>03</span> Trust and control</li>
                <li><span>04</span> Personal expression</li>
              </ul>
            </div>

            <div className="about-creator">
              <span className="about-creator-mark" aria-hidden="true">K</span>
              <div>
                <span className="eyebrow">THE PERSON BEHIND THE IDEA</span>
                <p>Designed &amp; Developed by Kartik</p>
                <span className="about-creator-caption">Creator of KERNWERK</span>
              </div>
            </div>
          </section>
        )}

        {page === "home" && (
          <section className="page-section">
            <div className="welcome-hero">
              <div className="hero-doodle">âœ¦</div>
              <span className="hero-tag">
                <Sparkles size={14} /> WELCOME TO YOUR SPACE
              </span>

              <h2>
                Make connections.<br />
                <span>Make memories.</span>
              </h2>

              <p>
                Your community is waiting. Discover people, connect with
                friends and start conversations.
              </p>

              <button
                className="hero-btn"
                onClick={() => setPage("discover")}
              >
                Explore network <Compass size={17} />
              </button>

              <div className="hero-decoration">âœ§</div>
            </div>

            <div className="stats-grid">
              <div className="stat-card">
                <Users />
                <strong>{friends.length}</strong>
                <span>Your friends</span>
              </div>

              <div className="stat-card">
                <UserPlus />
                <strong>{requests.length}</strong>
                <span>New requests</span>
              </div>

              <div className="stat-card">
                <MessageCircle />
                <strong>{friends.length}</strong>
                <span>Chat contacts</span>
              </div>
            </div>

            <div className="section-heading">
              <div>
                <span className="eyebrow">YOUR COMMUNITY</span>
                <h2>Quick access</h2>
              </div>
            </div>

            <div className="quick-grid">
              <button
                className="quick-card"
                onClick={() => setPage("discover")}
              >
                <Compass />
                <strong>Discover people</strong>
                <span>Find new connections</span>
              </button>

              <button
                className="quick-card"
                onClick={() => setPage("friends")}
              >
                <Users />
                <strong>Your friends</strong>
                <span>See your connections</span>
              </button>

              <button
                className="quick-card"
                onClick={() => setPage("chat")}
              >
                <MessageCircle />
                <strong>Open chat</strong>
                <span>Talk with your friends</span>
              </button>
            </div>
          </section>
        )}

        {page === "discover" && (
          <section className="page-section">
            <div className="section-heading">
              <div>
                <span className="eyebrow">FIND YOUR PEOPLE</span>
                <h2>Discover members</h2>
              </div>
            </div>

            <div className="search-box">
              <Search />
              <input
                value={search}
                onChange={e => setSearch(e.target.value)}
                placeholder="Search by name or username..."
              />
            </div>

            <div className="people-grid">
              {filteredProfiles
                .filter(p => !friendIds.includes(p.id))
                .map(profile => {
                  const alreadySent = requestedIds.includes(profile.id);

                  return (
                    <div className="person-card" key={profile.id}>
                      <button
                        className="profile-open"
                        onClick={() => openProfile(profile)}
                      >
                        <div className="person-avatar">
                          {profile.avatarUrl ? (
                            <img src={profile.avatarUrl} alt="" />
                          ) : (
                            (profile.display_name ||
                              profile.username ||
                              "?").charAt(0).toUpperCase()
                          )}
                        </div>

                        <h3>{profile.display_name || profile.username}</h3>
                        <p>@{profile.username}</p>
                      </button>

                      <button
                        className={
                          alreadySent
                            ? "outline-btn disabled-btn"
                            : "primary-btn"
                        }
                        disabled={alreadySent}
                        onClick={() => sendFriendRequest(profile.id)}
                      >
                        {alreadySent ? (
                          <><Check size={16} /> Request sent</>
                        ) : (
                          <><UserPlus size={16} /> Add friend</>
                        )}
                      </button>
                    </div>
                  );
                })}

              {filteredProfiles.length === 0 && (
                <div className="empty-state">No members found yet.</div>
              )}
            </div>
          </section>
        )}

        {page === "requests" && (
          <section className="page-section">
            <div className="section-heading">
              <div>
                <span className="eyebrow">CONNECTIONS</span>
                <h2>Friend requests</h2>
              </div>
            </div>

            {requests.length === 0 ? (
              <div className="empty-state">
                <UserPlus size={32} />
                <h3>All caught up!</h3>
                <p>You don't have any new requests.</p>
              </div>
            ) : (
              <div className="request-list">
                {requests.map(request => {
                  const sender = profiles.find(
                    p => p.id === request.sender_id
                  );

                  return (
                    <div className="request-card" key={request.id}>
                      <div className="person-avatar">
                        {sender?.avatarUrl ? (
                          <img src={sender.avatarUrl} alt="" />
                        ) : (
                          (sender?.display_name ||
                            sender?.username ||
                            "?").charAt(0).toUpperCase()
                        )}
                      </div>

                      <div className="request-info">
                        <strong>
                          {sender?.display_name || "KERNWERK member"}
                        </strong>
                        <span>
                          @{sender?.username || "member"} wants to connect
                        </span>
                      </div>

                      <button
                        className="accept-btn"
                        onClick={() =>
                          respondToRequest(request.id, "accepted")
                        }
                      >
                        <Check size={17} /> Accept
                      </button>

                      <button
                        className="reject-btn"
                        onClick={() =>
                          respondToRequest(request.id, "rejected")
                        }
                      >
                        <X size={17} />
                      </button>
                    </div>
                  );
                })}
              </div>
            )}
          </section>
        )}

        {page === "friends" && (
          <section className="page-section">
            <div className="section-heading">
              <div>
                <span className="eyebrow">YOUR PEOPLE</span>
                <h2>Friends</h2>
              </div>
            </div>

            {friends.length === 0 ? (
              <div className="empty-state">
                <Users size={32} />
                <h3>Your circle starts here</h3>
                <p>Discover people and send a friend request.</p>
                <button
                  className="primary-btn"
                  onClick={() => setPage("discover")}
                >
                  Discover people
                </button>
              </div>
            ) : (
              <div className="people-grid">
                {friends.map(friend => (
                  <div className="person-card" key={friend.id}>
                    <button
                      className="profile-open"
                      onClick={() => openProfile(friend)}
                    >
                      <div className="person-avatar">
                        {friend.avatarUrl ? (
                          <img src={friend.avatarUrl} alt="" />
                        ) : (
                          (friend.display_name ||
                            friend.username).charAt(0).toUpperCase()
                        )}
                      </div>

                      <h3>{friend.display_name || friend.username}</h3>
                      <p>@{friend.username}</p>
                    </button>

                    <button
                      className="primary-btn"
                      onClick={() => {
                        setActiveFriend(friend);
                        setPage("chat");
                      }}
                    >
                      <MessageCircle size={16} /> Message
                    </button>

                    <button
                      className="outline-btn"
                      onClick={() => removeFriend(friend)}
                    >
                      <Trash2 size={15} /> Remove friend
                    </button>

                    <button
                      className="danger-btn"
                      onClick={() => blockUser(friend)}
                    >
                      <ShieldBan size={15} /> Block
                    </button>
                  </div>
                ))}
              </div>
            )}
          </section>
        )}

        {page === "chat" && (
          <section className="page-section chat-page">
            <div className="section-heading">
              <div>
                <span className="eyebrow">STAY CONNECTED</span>
                <h2>Your chats</h2>
              </div>
            </div>

            <div className={`chat-layout ${activeFriend ? "mobile-chat-conversation" : "mobile-chat-contacts"}`}>
              <div className="chat-contacts">
                <div className="chat-list-title">
                  MESSAGES <span>{friends.length}</span>
                </div>

                <div className="chat-search-box">
                  <Search size={17} />
                  <input
                    type="search"
                    value={chatSearch}
                    onChange={e => setChatSearch(e.target.value)}
                    placeholder="Search friends by name or username..."
                    aria-label="Search chat contacts"
                  />
                </div>

                {friends.length === 0 ? (
                  <div className="chat-empty">
                    Add friends to start chatting.
                  </div>
                ) : filteredFriends.length === 0 ? (
                  <div className="chat-empty">No friends match your search.</div>
                ) : (
                  filteredFriends.map(friend => (
                    <button
                      key={friend.id}
                      className={
                        activeFriend?.id === friend.id
                          ? "chat-contact active"
                          : "chat-contact"
                      }
                      onClick={() => {
                        setActiveFriend(friend);
                        setReplyingTo(null);
                        cancelEditingMessage();
                      }}
                    >
                      <div className="person-avatar small">
                        {friend.avatarUrl ? (
                          <img src={friend.avatarUrl} alt="" />
                        ) : (
                          (friend.display_name ||
                            friend.username).charAt(0).toUpperCase()
                        )}
                      </div>

                      <div>
                        <strong>
                          {friend.display_name || friend.username}
                        </strong>
                        <span>@{friend.username}</span>
                      </div>
                    </button>
                  ))
                )}
              </div>

              <div className="chat-conversation">
                {activeFriend ? (
                  <>
                    <div className="conversation-header">
                      <button
                        className="mobile-back"
                        onClick={() => {
                          setActiveFriend(null);
                          setReplyingTo(null);
                          cancelEditingMessage();
                        }}
                      >
                        <ArrowLeft />
                      </button>

                      <div className="person-avatar small">
                        {activeFriend.avatarUrl ? (
                          <img src={activeFriend.avatarUrl} alt="" />
                        ) : (
                          (activeFriend.display_name ||
                            activeFriend.username).charAt(0).toUpperCase()
                        )}
                      </div>

                      <div>
                        <strong>
                          {activeFriend.display_name || activeFriend.username}
                        </strong>
                        <span>@{activeFriend.username}</span>
                      </div>
                    </div>

                    <div className="message-list">
                      {messages.map(message => {
                        const isOwn =
                          message.sender_id === session.user.id;

                        const repliedMessage = message.reply_to
                          ? messages.find(m => m.id === message.reply_to)
                          : null;

                        const isEditing =
                          editingMessageId === message.id;

                        return (
                          <div
                            key={message.id}
                            className={
                              isOwn
                                ? "message-row own"
                                : "message-row"
                            }
                          >
                            <div className="message-bubble">
                              {repliedMessage && (
                                <div className="message-reply-quote">
                                  <span>
                                    {repliedMessage.sender_id === session.user.id
                                      ? "You"
                                      : activeFriend.display_name ||
                                        activeFriend.username}
                                  </span>

                                  <p>
                                    {getMessagePreview(repliedMessage)}
                                  </p>
                                </div>
                              )}

                              {isEditing ? (
                                <div className="chat-edit-form">
                                  <textarea
                                    value={editText}
                                    onChange={e => setEditText(e.target.value)}
                                    autoFocus
                                    rows={3}
                                  />

                                  <div className="chat-edit-actions">
                                    <button
                                      type="button"
                                      onClick={() =>
                                        saveEditedMessage(message.id)
                                      }
                                    >
                                      <Check size={15} /> Save
                                    </button>

                                    <button
                                      type="button"
                                      onClick={cancelEditingMessage}
                                    >
                                      <X size={15} /> Cancel
                                    </button>
                                  </div>
                                </div>
                              ) : message.imagePath ? (
                                message.imageUrl ? (
                                  <a
                                    href={message.imageUrl}
                                    target="_blank"
                                    rel="noreferrer"
                                  >
                                    <img
                                      className="chat-image"
                                      src={message.imageUrl}
                                      alt="Chat attachment"
                                    />
                                  </a>
                                ) : (
                                  <span>Photo unavailable</span>
                                )
                              ) : (
                                <div className="message-content">
                                  {message.content}
                                </div>
                              )}

                              {!isEditing && (
                                <div className="message-actions">
                                  <button
                                    type="button"
                                    className="message-action-btn"
                                    title="Reply"
                                    onClick={() => replyToMessage(message)}
                                  >
                                    <Reply size={14} />
                                  </button>


                                  {isOwn && !message.imagePath && (
                                    <button
                                      type="button"
                                      className="message-action-btn"
                                      title="Edit message"
                                      onClick={() => startEditingMessage(message)}
                                    >
                                      <Pencil size={14} />
                                    </button>
                                  )}

                                  {isOwn && (
                                    <button
                                      type="button"
                                      className="message-action-btn delete"
                                      title="Delete message"
                                      onClick={() => deleteMessage(message)}
                                    >
                                      <Trash2 size={14} />
                                    </button>
                                  )}
                                </div>
                              )}
                            </div>
                          </div>
                        );
                      })}

                      {messages.length === 0 && (
                        <div className="empty-chat">
                          Say hello and start the conversation! âœ¨
                        </div>
                      )}
                    </div>

                    {replyingTo && (
                      <div className="chat-reply-preview">
                        <div>
                          <strong>
                            Replying to{" "}
                            {replyingTo.sender_id === session.user.id
                              ? "yourself"
                              : activeFriend.display_name ||
                                activeFriend.username}
                          </strong>

                          <p>{getMessagePreview(replyingTo)}</p>
                        </div>

                        <button
                          type="button"
                          onClick={() => setReplyingTo(null)}
                          title="Cancel reply"
                        >
                          <X size={18} />
                        </button>
                      </div>
                    )}

                    <form
                      className="message-form"
                      onSubmit={sendMessage}
                    >
                      <label
                        className="chat-photo-btn"
                        title="Send photo"
                      >
                        <ImagePlus size={20} />
                        <input
                          type="file"
                          accept="image/*"
                          hidden
                          onChange={sendChatPhoto}
                          disabled={busy}
                        />
                      </label>

                      <input
                        value={messageText}
                        onChange={e => setMessageText(e.target.value)}
                        placeholder={
                          replyingTo
                            ? "Write your reply..."
                            : "Write a message..."
                        }
                      />

                      <button
                        type="submit"
                        disabled={!messageText.trim() || busy}
                      >
                        <Send size={19} />
                      </button>
                    </form>
                  </>
                ) : (
                  <div className="empty-chat">
                    <MessageCircle size={42} />
                    <h3>Select a conversation</h3>
                    <p>Choose a friend to start chatting.</p>
                  </div>
                )}
              </div>
            </div>
          </section>
        )}

        {page === "profile" && (
          <section className="page-section">
            <div className="section-heading">
              <div>
                <span className="eyebrow">YOUR SPACE</span>
                <h2>
                  {isOwnProfile ? "My Profile" : "Member Profile"}
                </h2>
              </div>
            </div>

            <div className="profile-card">
              <div className="profile-cover" />

              <div className="profile-main">
                <div className="large-avatar">
                  {profileAvatar ? (
                    <img src={profileAvatar} alt="Profile" />
                  ) : (
                    (profileToShow.display_name ||
                      profileToShow.username ||
                      "U").charAt(0).toUpperCase()
                  )}
                </div>

                <h2>
                  {profileToShow.display_name ||
                    profileToShow.username ||
                    "Your profile"}
                </h2>

                <p>@{profileToShow.username || "username"}</p>

                {isOwnProfile ? (
                  <label className="upload-btn">
                    <Camera size={17} /> Change profile photo
                    <input
                      type="file"
                      accept="image/*"
                      hidden
                      onChange={e =>
                        uploadImage(e.target.files?.[0], true)
                      }
                    />
                  </label>
                ) : (
                  <div className="profile-actions">
                    {friendIds.includes(profileToShow.id) && (
                      <button
                        className="primary-btn"
                        onClick={() => {
                          setActiveFriend(profileToShow);
                          setPage("chat");
                        }}
                      >
                        <MessageCircle size={16} /> Message
                      </button>
                    )}

                    <button
                      className="danger-btn"
                      onClick={() => blockUser(profileToShow)}
                    >
                      <ShieldBan size={16} /> Block user
                    </button>
                  </div>
                )}
              </div>
            </div>

            <div className="section-heading gallery-heading">
              <div>
                <span className="eyebrow">MEMORIES</span>
                <h2>Photos</h2>
              </div>

              {isOwnProfile && (
                <label className="upload-btn">
                  <ImagePlus size={17} /> Add photos
                  <input
                    type="file"
                    accept="image/*"
                    multiple
                    hidden
                    onChange={async e => {
                      for (const file of Array.from(
                        e.target.files || []
                      )) {
                        await uploadImage(file, false);
                      }
                      e.target.value = "";
                    }}
                  />
                </label>
              )}
            </div>

            <div className="gallery-grid">
              {profilePhotos.map(photo => (
                <div className="gallery-photo" key={photo.id}>
                  <img
                    src={photo.url}
                    alt={photo.caption || "Profile photo"}
                  />

                  {isOwnProfile && (
                    <button
                      onClick={() => deletePhoto(photo)}
                      title="Delete photo"
                    >
                      <Trash2 size={16} />
                    </button>
                  )}
                </div>
              ))}

              {profilePhotos.length === 0 && (
                <div className="empty-state">
                  No photos added yet.
                </div>
              )}
            </div>

            {!isOwnProfile &&
              !friendIds.includes(profileToShow.id) && (
                <p className="muted">
                  You need to be accepted friends to view this member's photos.
                </p>
              )}

            {isOwnProfile && (
              <div className="settings-card">
                <h3>Account details</h3>
                <p>Username: @{currentProfile.username || "Not set"}</p>
                <p>Email: {session.user.email}</p>
              </div>
            )}
          </section>
        )}

        {page === "settings" && (
          <section className="page-section">
            <div className="section-heading">
              <div>
                <span className="eyebrow">YOUR ACCOUNT</span>
                <h2>Settings</h2>
              </div>
            </div>

            <div className="settings-card">
              <button className="about-settings-link" onClick={() => setPage("about")}>
                <Info size={19} />
                <span><strong>About KERNWERK</strong><small>Our vision, values, and product pillars</small></span>
                <ArrowLeft size={17} className="about-settings-arrow" />
              </button>
              <div className="settings-divider" />
              <div className="theme-settings">
                <div className="settings-heading">
                  <div className="person-avatar">
                    <Sparkles />
                  </div>

                  <div>
                    <h3>Appearance & themes</h3>
                    <p>Make your KERNWERK space yours.</p>
                  </div>
                </div>

                <label htmlFor="kernwerk-theme">
                  Choose your theme
                </label>

                <select
                  id="kernwerk-theme"
                  value={theme}
                  onChange={e => setTheme(e.target.value)}
                >
                  <option value="dark">ðŸŒ™ Dark theme</option>
                  <option value="light">â˜€ï¸ Light theme</option>
                  <option value="warm">ðŸ‘ Warm theme</option>
                </select>

                <label htmlFor="kernwerk-accent">
                  Customize accent color
                </label>

                <div className="accent-picker">
                  <input
                    id="kernwerk-accent"
                    type="color"
                    value={accentColor}
                    onChange={e => setAccentColor(e.target.value)}
                  />
                  <span>{accentColor.toUpperCase()}</span>
                </div>

                <p className="theme-note">
                  Your appearance preferences are saved automatically.
                </p>
              </div>

              <div className="settings-divider" />

              <div className="settings-heading">
                <div className="person-avatar"><User /></div>
                <div>
                  <h3>Profile information</h3>
                  <p>Update your display name.</p>
                </div>
              </div>

              <form onSubmit={saveProfile}>
                <label>Display name</label>
                <div className="input-wrap">
                  <User />
                  <input
                    value={displayName}
                    onChange={e => setDisplayName(e.target.value)}
                    placeholder="Your display name"
                  />
                </div>

                <button className="primary-btn">
                  Save changes
                </button>
              </form>

              <div className="settings-divider" />

              <h3><KeyRound size={19} /> Change password</h3>

              <form onSubmit={changePassword}>
                <label>New password</label>
                <div className="input-wrap">
                  <Lock />
                  <input
                    type="password"
                    minLength={8}
                    value={settingsPassword}
                    onChange={e => setSettingsPassword(e.target.value)}
                    required
                    placeholder="At least 8 characters"
                  />
                </div>

                <label>Confirm new password</label>
                <div className="input-wrap">
                  <Lock />
                  <input
                    type="password"
                    minLength={8}
                    value={confirmSettingsPassword}
                    onChange={e =>
                      setConfirmSettingsPassword(e.target.value)
                    }
                    required
                    placeholder="Confirm new password"
                  />
                </div>

                <button className="primary-btn">
                  Update password
                </button>
              </form>

              <div className="settings-divider" />

              <h3><Clock size={19} /> Auto logout</h3>
              <p>Automatically log out when you are inactive.</p>

              <label className="toggle-row">
                <span>Enable auto logout</span>
                <input
                  type="checkbox"
                  checked={autoLogout}
                  onChange={e => saveAutoLogout(e.target.checked)}
                />
              </label>

              <label>Logout after</label>

              <select
                value={autoLogoutMinutes}
                onChange={e =>
                  saveAutoLogout(autoLogout, e.target.value)
                }
              >
                <option value="1">1 minute</option>
                <option value="5">5 minutes</option>
                <option value="10">10 minutes</option>
                <option value="15">15 minutes</option>
                <option value="30">30 minutes</option>
                <option value="60">1 hour</option>
                <option value="120">2 hours</option>
              </select>

              <div className="settings-divider" />

              <h3><ShieldBan size={19} /> Blocked accounts</h3>

              {blockedUsers.length === 0 ? (
                <p>No blocked users.</p>
              ) : (
                blockedUsers.map(id => (
                  <div className="blocked-row" key={id}>
                    <span>{id.slice(0, 8)}...</span>
                    <button
                      className="outline-btn"
                      onClick={() => unblockUser(id)}
                    >
                      Unblock
                    </button>
                  </div>
                ))
              )}

              <div className="settings-divider" />

              <button className="danger-btn" onClick={logout}>
                <LogOut size={17} /> Log out
              </button>
            </div>
          </section>
        )}
      </main>

      <nav className="mobile-nav">
        {NAV.filter(item => item.id !== "about").map(item => {
          const Icon = item.icon;

          return (
            <button
              key={item.id}
              className={
                page === item.id
                  ? "mobile-nav-item active"
                  : "mobile-nav-item"
              }
              onClick={() => {
                setPage(item.id);
                setSelectedProfile(null);
                setActiveFriend(null);
              }}
            >
              <Icon size={20} />
              <span>{item.label}</span>
            </button>
          );
        })}
      </nav>

      {toast && <div className="toast">{toast}</div>}
    </div>
  );
}





